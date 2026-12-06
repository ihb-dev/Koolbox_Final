import {createHash} from "node:crypto";

import {getApps, initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore, Timestamp} from "firebase-admin/firestore";
import {getMessaging, Message} from "firebase-admin/messaging";
import {logger} from "firebase-functions";
import {HttpsError, onCall} from "firebase-functions/v2/https";

import {
  AdminNotificationRequest,
  NotificationRequestValidationError,
  parseAdminNotificationRequest,
} from "./admin_notification_policy";

if (getApps().length === 0) initializeApp();

const db = getFirestore();
const KOOLBOX_SUPER_ADMIN_ROLE_ID = "e6b30c67-8bcf-4971-aaf7-b5e23284b77b";

export const sendAdminNotification = onCall(
  {enforceAppCheck: true, maxInstances: 3},
  async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to send a notification.");

    const admin = await db.collection("admin").doc(request.auth.uid).get();
    const hasOwnerRole = admin.exists && admin.get("isActive") === true &&
      admin.get("roleId") === KOOLBOX_SUPER_ADMIN_ROLE_ID;
    const hasNotificationClaim = request.auth.token.notificationAdmin === true;
    if (!admin.exists || admin.get("isActive") !== true || (!hasOwnerRole && !hasNotificationClaim)) {
      throw new HttpsError("permission-denied", "An active notification administrator is required.");
    }

    let input: AdminNotificationRequest;
    try {
      input = parseAdminNotificationRequest(request.data);
    } catch (error) {
      if (error instanceof NotificationRequestValidationError) {
        throw new HttpsError("invalid-argument", "The notification request is invalid.");
      }
      throw error;
    }

    const target = input.token ? {token: input.token} : input.topic ? {topic: input.topic} : null;
    let notificationRef: FirebaseFirestore.DocumentReference | null = null;
    let duplicate = false;

    if (input.saveNotification && input.recipient && input.notificationId) {
      const notificationId = createHash("sha256")
        .update(`${request.auth.uid}:${input.notificationId}`)
        .digest("hex");
      notificationRef = db.collection("notification").doc(notificationId);
      const requestHash = hashNotificationRequest(input, target);
      const claim = await db.runTransaction(async (transaction) => {
        const existing = await transaction.get(notificationRef!);
        const now = Timestamp.now();
        if (!existing.exists) {
          transaction.create(notificationRef!, {
            id: notificationId,
            type: input.data.type ?? "general",
            userType: input.recipient!.userType,
            title: input.title,
            description: input.body,
            orderId: input.data.orderId ?? input.data.transactionId ?? "",
            customerId: input.recipient!.customerId ?? "",
            ownerId: input.recipient!.ownerId ?? "",
            driverId: input.recipient!.driverId ?? "",
            employeeId: input.recipient!.employeeId ?? "",
            senderId: input.data.senderId ?? request.auth!.uid,
            isRead: false,
            createdAt: FieldValue.serverTimestamp(),
            requestHash,
            deliveryStatus: target ? "sending" : "not_requested",
            pushAttemptAt: target ? now : null,
            pushAttempts: target ? 1 : 0,
          });
          return {shouldSend: target !== null, duplicate: false};
        }

        if (existing.get("requestHash") !== requestHash) {
          throw new HttpsError("already-exists", "The notification request ID has already been used.");
        }
        const status = existing.get("deliveryStatus");
        if (!target || status === "sent" || status === "not_requested") {
          return {shouldSend: false, duplicate: true};
        }
        const attemptAt = existing.get("pushAttemptAt");
        const isRecentAttempt = status === "sending" && attemptAt instanceof Timestamp &&
          now.toMillis() - attemptAt.toMillis() < 120_000;
        if (isRecentAttempt) return {shouldSend: false, duplicate: true};

        transaction.update(notificationRef!, {
          deliveryStatus: "sending",
          pushAttemptAt: now,
          pushAttempts: FieldValue.increment(1),
          pushFailureCode: FieldValue.delete(),
        });
        return {shouldSend: true, duplicate: true};
      });
      duplicate = claim.duplicate;
      if (!claim.shouldSend) {
        return {accepted: true, duplicate, pushAttempted: false};
      }
    }

    if (!target) return {accepted: true, duplicate, pushAttempted: false};

    const message: Message = {
      ...target,
      notification: {title: input.title, body: input.body},
      data: {
        ...input.data,
        title: input.title,
        body: input.body,
        click_action: "FLUTTER_NOTIFICATION_CLICK",
      },
      android: {
        notification: {
          channelId: input.isNewOrder ? "orders_channel" : "default_channel",
          sound: input.isNewOrder ? "order_sound" : "default",
        },
      },
      apns: {
        headers: {"apns-priority": "10"},
        payload: {
          aps: {
            alert: {title: input.title, body: input.body},
            sound: input.isNewOrder ? "order_sound.wav" : "default",
            contentAvailable: true,
          },
        },
      },
    };

    try {
      await getMessaging().send(message);
    } catch (error) {
      if (notificationRef) {
        try {
          await notificationRef.update({
            deliveryStatus: "failed",
            pushFailureCode: errorCode(error),
            pushAttemptAt: FieldValue.delete(),
          });
        } catch {
          logger.warn("Could not persist admin notification delivery failure.", {
            requestId: input.notificationId ?? "",
          });
        }
      }
      // FCM tokens and notification payloads are deliberately excluded from logs.
      logger.warn("Admin notification delivery failed.", {
        errorCode: errorCode(error),
        requestId: input.notificationId ?? "",
      });
      throw new HttpsError("unavailable", "The notification could not be delivered.");
    }

    if (notificationRef) {
      await notificationRef.update({
        deliveryStatus: "sent",
        pushSentAt: FieldValue.serverTimestamp(),
        pushAttemptAt: FieldValue.delete(),
        pushFailureCode: FieldValue.delete(),
      });
    }
    return {accepted: true, duplicate, pushAttempted: true};
  },
);

function hashNotificationRequest(
  input: AdminNotificationRequest,
  target: {token: string} | {topic: string} | null,
): string {
  const sortedData = Object.fromEntries(
    Object.entries(input.data).sort(([left], [right]) => left.localeCompare(right)),
  );
  const targetFingerprint = target && "token" in target
    ? {tokenHash: createHash("sha256").update(target.token).digest("hex")}
    : target;
  return createHash("sha256")
    .update(JSON.stringify({title: input.title, body: input.body, data: sortedData, target: targetFingerprint}))
    .digest("hex");
}

function errorCode(error: unknown): string {
  if (typeof error !== "object" || error === null || !("code" in error)) return "unknown";
  const code = error.code;
  return typeof code === "string" || typeof code === "number" ? String(code).slice(0, 64) : "unknown";
}
