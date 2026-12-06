import {createHash} from "node:crypto";

import {getApps, initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {CallableRequest, HttpsError, onCall} from "firebase-functions/v2/https";

if (getApps().length === 0) initializeApp();

const db = getFirestore();
type Data = Record<string, unknown>;
type AccountRole = "customer" | "owner" | "driver";
type TransactionalEmailType = "signup" | "refer_and_earn" | "restaurant_added" | "order_delivered";

export type EmailRequest = {
  type: TransactionalEmailType;
  referralCode?: string;
  vendorId?: string;
  orderId?: string;
};

function isRecord(value: unknown): value is Data {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function text(value: unknown): string {
  if (typeof value === "string") return value.trim();
  if (typeof value === "number" && Number.isFinite(value)) return String(value);
  return "";
}

function validEmail(value: string): boolean {
  return value.length <= 254 && /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

export function normalizeEmailRequest(value: unknown): EmailRequest {
  if (!isRecord(value)) throw new HttpsError("invalid-argument", "Invalid email request.");
  const type = value.type;
  if (type !== "signup" && type !== "refer_and_earn" &&
    type !== "restaurant_added" && type !== "order_delivered") {
    throw new HttpsError("invalid-argument", "Unsupported email type.");
  }

  const readId = (field: string, maximum = 128): string => {
    const raw = value[field];
    const result = typeof raw === "string" ? raw.trim() : "";
    if (!result || result.length > maximum) {
      throw new HttpsError("invalid-argument", `A valid ${field} is required.`);
    }
    return result;
  };

  if (type === "refer_and_earn") return {type, referralCode: readId("referralCode", 64)};
  if (type === "restaurant_added") return {type, vendorId: readId("vendorId")};
  if (type === "order_delivered") return {type, orderId: readId("orderId")};
  // Caller-provided `to`, `variables`, SMTP settings, and passwords are
  // intentionally not part of the accepted request shape.
  return {type};
}

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;")
    .replaceAll("'", "&#39;");
}

export function replaceTemplateValues(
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
  ownerId: string,
  recipient: string,
  templateType: TransactionalEmailType,
  values: Record<string, string>,
): Promise<boolean> {
  if (!validEmail(recipient)) {
    throw new HttpsError("failed-precondition", "The account has no valid email address.");
  }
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
      ownerId,
      createdAt: FieldValue.serverTimestamp(),
      status: "queued",
    });
    transaction.create(mailRef, {
      ownerId,
      to: recipient,
      message: {subject, html},
    });
    return true;
  });
}

async function getAccount(uid: string): Promise<{role: AccountRole; data: Data}> {
  const [customer, owner, driver] = await Promise.all([
    db.collection("customers").doc(uid).get(),
    db.collection("owner").doc(uid).get(),
    db.collection("driver").doc(uid).get(),
  ]);
  const matches: Array<{role: AccountRole; data: Data}> = [];
  if (customer.exists) matches.push({role: "customer", data: customer.data() ?? {}});
  if (owner.exists) matches.push({role: "owner", data: owner.data() ?? {}});
  if (driver.exists) matches.push({role: "driver", data: driver.data() ?? {}});
  if (matches.length !== 1) {
    throw new HttpsError("permission-denied", "A single active account profile is required.");
  }
  if (matches[0].role === "customer" && matches[0].data.isActive !== true) {
    throw new HttpsError("permission-denied", "An active customer account is required.");
  }
  if (matches[0].role === "driver" && matches[0].data.status === "deleted") {
    throw new HttpsError("permission-denied", "This driver account is no longer active.");
  }
  return matches[0];
}

function fullName(data: Data): string {
  return `${text(data.firstName)} ${text(data.lastName)}`.trim();
}

function phoneNumber(data: Data): string {
  return `${text(data.countryCode)} ${text(data.phoneNumber)}`.trim();
}

function addressText(value: unknown): string {
  if (typeof value === "string") return value.trim();
  if (!isRecord(value)) return "";
  return text(value.address);
}

function referralCollection(role: unknown): string | null {
  switch (text(role)) {
  case "user":
  case "customer":
    return "customers";
  case "owner":
    return "owner";
  case "driver":
    return "driver";
  default:
    return null;
  }
}

async function buildEmail(
  uid: string,
  account: {role: AccountRole; data: Data},
  input: EmailRequest,
): Promise<{recipient: string; dedupeKey: string; values: Record<string, string>}> {
  const baseValues: Record<string, string> = {
    name: fullName(account.data),
    app_name: "Koolbox",
  };
  if (input.type === "signup") {
    return {
      recipient: text(account.data.email),
      dedupeKey: `${uid}:signup`,
      values: baseValues,
    };
  }

  if (input.type === "refer_and_earn") {
    const referrerQuery = await db.collection("referral")
      .where("referralCode", "==", input.referralCode)
      .limit(1)
      .get();
    if (referrerQuery.empty) throw new HttpsError("not-found", "Referral code was not found.");

    const referrerSnapshot = referrerQuery.docs[0];
    const referrerReferral = referrerSnapshot.data();
    const referrerId = text(referrerReferral.userId) || referrerSnapshot.id;
    const callerReferral = await db.collection("referral").doc(uid).get();
    if (!callerReferral.exists || text(callerReferral.get("userId")) !== uid ||
      text(callerReferral.get("referralBy")) !== referrerId ||
      text(callerReferral.get("referralRole")) !== text(referrerReferral.role)) {
      throw new HttpsError("permission-denied", "The referral relationship could not be verified.");
    }

    const referrerCollection = referralCollection(referrerReferral.role);
    if (!referrerCollection) throw new HttpsError("failed-precondition", "Referral account is invalid.");
    const referrer = await db.collection(referrerCollection).doc(referrerId).get();
    if (!referrer.exists) throw new HttpsError("failed-precondition", "Referral account was not found.");

    const amountSnapshot = await db.collection("settings").doc("constant").get();
    return {
      recipient: text(referrer.get("email")),
      dedupeKey: `${uid}:refer_and_earn:${referrerId}`,
      values: {
        ...baseValues,
        name: fullName(referrer.data() ?? {}),
        referral_name: fullName(account.data),
        amount: text(amountSnapshot.get("referral_Amount")),
      },
    };
  }

  if (input.type === "restaurant_added") {
    if (account.role !== "owner") {
      throw new HttpsError("permission-denied", "Only a restaurant owner can request this email.");
    }
    const vendor = await db.collection("vendors").doc(input.vendorId!).get();
    if (!vendor.exists || text(vendor.get("ownerId")) !== uid) {
      throw new HttpsError("permission-denied", "The restaurant does not belong to this account.");
    }
    const vendorData = vendor.data() ?? {};
    return {
      recipient: text(account.data.email),
      dedupeKey: `${uid}:restaurant_added:${input.vendorId}`,
      values: {
        ...baseValues,
        restaurant_name: text(vendorData.vendorName),
        restaurant_address: addressText(vendorData.address),
        restaurant_phone: phoneNumber(account.data),
      },
    };
  }

  if (account.role !== "driver") {
    throw new HttpsError("permission-denied", "Only the assigned driver can request this email.");
  }
  const order = await db.collection("orders").doc(input.orderId!).get();
  if (!order.exists || text(order.get("driverId")) !== uid ||
    (order.get("driverDeliveryReported") !== true && order.get("deliveryVerified") !== true)) {
    throw new HttpsError("permission-denied", "The delivery has not been verified for this driver.");
  }
  const customerId = text(order.get("customerId"));
  const customer = customerId ? await db.collection("customers").doc(customerId).get() : null;
  if (!customer?.exists) throw new HttpsError("failed-precondition", "The customer account was not found.");
  const vendorId = text(order.get("vendorId"));
  const vendor = vendorId ? await db.collection("vendors").doc(vendorId).get() : null;
  return {
    recipient: text(customer.get("email")),
    dedupeKey: `${uid}:order_delivered:${input.orderId}`,
    values: {
      name: fullName(customer.data() ?? {}),
      app_name: "Koolbox",
      order_id: text(order.get("id")) || input.orderId!,
      restaurant_name: text(vendor?.get("vendorName")),
      total_amount: text(order.get("totalAmount")),
      delivery_address: addressText(order.get("customerAddress")),
    },
  };
}

async function handleEmailRequest(request: CallableRequest<unknown>): Promise<{queued: boolean; duplicate: boolean}> {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to request an email.");
  const input = normalizeEmailRequest(request.data);
  const account = await getAccount(request.auth.uid);
  const email = await buildEmail(request.auth.uid, account, input);
  const requestId = createHash("sha256").update(email.dedupeKey).digest("hex");
  const queued = await queueTemplateEmail(requestId, request.auth.uid, email.recipient, input.type, email.values);
  return {queued, duplicate: !queued};
}

// queueCustomerEmail remains as a backwards-compatible callable for the
// customer app. Partner clients use queueAccountEmail; both enforce the same
// server-derived recipients, template allowlist, and App Check requirement.
export const queueCustomerEmail = onCall({enforceAppCheck: true}, handleEmailRequest);
export const queueAccountEmail = onCall({enforceAppCheck: true}, handleEmailRequest);
