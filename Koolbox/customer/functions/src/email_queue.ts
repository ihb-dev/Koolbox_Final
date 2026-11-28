import {createHash} from "node:crypto";

import {getApps, initializeApp} from "firebase-admin/app";
import {getAuth} from "firebase-admin/auth";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

if (getApps().length === 0) initializeApp();

const db = getFirestore();

function text(value: unknown): string {
  return typeof value === "string" ? value.trim() : "";
}

function validEmail(value: string): boolean {
  return value.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

function replaceTemplateValues(
  template: string,
  values: Record<string, string>,
  html: boolean,
): string {
  return Object.entries(values).reduce((result, [key, value]) => {
    const safeValue = html ? escapeHtml(value) : value.replace(/[\r\n]/g, " ");
    return result
      .replaceAll(`{{${key}}}`, safeValue)
      .replaceAll(`{{ ${key} }}`, safeValue);
  }, template);
}

async function queueTemplateEmail(
  requestId: string,
  recipient: string,
  templateType: string,
  values: Record<string, string>,
): Promise<boolean> {
  const templates = await db.collection("email_template")
    .where("type", "==", templateType)
    .limit(1)
    .get();
  if (templates.empty) {
    throw new HttpsError("failed-precondition", "Email template is not configured.");
  }

  const template = templates.docs[0].data();
  if (template.status !== true) {
    throw new HttpsError("failed-precondition", "Email template is inactive.");
  }

  const subject = replaceTemplateValues(text(template.subject), values, false);
  const html = replaceTemplateValues(text(template.body), values, true);
  if (!subject || !html || subject.length > 200 || html.length > 100_000) {
    throw new HttpsError("failed-precondition", "Email template content is invalid.");
  }

  const requestRef = db.collection("email_delivery_requests").doc(requestId);
  const mailRef = db.collection("mail").doc(requestId);
  return db.runTransaction(async (transaction) => {
    const existing = await transaction.get(requestRef);
    if (existing.exists) return false;

    transaction.create(requestRef, {
      createdAt: FieldValue.serverTimestamp(),
      status: "queued",
    });
    transaction.create(mailRef, {
      to: recipient,
      message: {subject, html},
    });
    return true;
  });
}

export const queueCustomerEmail = onCall(
  {enforceAppCheck: true},
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in to request an email.");
    }

    const type = request.data?.type;
    if (type !== "signup" && type !== "refer_and_earn") {
      throw new HttpsError("invalid-argument", "Unsupported email type.");
    }

    const userId = request.auth.uid;
    const customer = await getFirestore().collection("customers").doc(userId).get();
    if (!customer.exists || customer.get("isActive") !== true) {
      throw new HttpsError("permission-denied", "An active customer account is required.");
    }

    const values: Record<string, string> = {
      name: `${text(customer.get("firstName"))} ${text(customer.get("lastName"))}`.trim(),
      app_name: "Koolbox",
    };
    let recipient: string;
    let dedupeKey = `${userId}:${type}`;

    if (type === "signup") {
      const authUser = await getAuth().getUser(userId);
      recipient = text(authUser.email);
      if (!validEmail(recipient)) {
        throw new HttpsError("failed-precondition", "The account has no email address.");
      }
    } else {
      const referralCode = text(request.data?.referralCode);
      if (!referralCode || referralCode.length > 64) {
        throw new HttpsError("invalid-argument", "A valid referral code is required.");
      }

      const referralSnapshot = await getFirestore().collection("referral")
        .where("referralCode", "==", referralCode)
        .limit(1)
        .get();
      if (referralSnapshot.empty) {
        throw new HttpsError("not-found", "Referral code was not found.");
      }

      const referral = referralSnapshot.docs[0].data();
      const referrerId = text(referral.userId);
      const role = text(referral.role);
      const collection = role === "user" ? "customers" : role === "owner" ? "owner" : role === "driver" ? "driver" : "";
      if (!referrerId || !collection) {
        throw new HttpsError("failed-precondition", "Referral account is invalid.");
      }

      const referrer = await getFirestore().collection(collection).doc(referrerId).get();
      if (!referrer.exists) {
        throw new HttpsError("failed-precondition", "Referral account was not found.");
      }
      recipient = text(referrer.get("email"));
      if (!validEmail(recipient)) {
        throw new HttpsError("failed-precondition", "Referral account has no email address.");
      }

      values.referral_name = values.name;
      values.name = `${text(referrer.get("firstName"))} ${text(referrer.get("lastName"))}`.trim();
      values.amount = text((await getFirestore().collection("settings").doc("constant").get())
        .get("referral_Amount"));
      dedupeKey = `${userId}:${type}:${referrerId}`;
    }

    const requestId = createHash("sha256").update(dedupeKey).digest("hex");
    const queued = await queueTemplateEmail(requestId, recipient, type, values);
    return {queued, duplicate: !queued};
  },
);
