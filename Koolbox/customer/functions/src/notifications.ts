import {createHash} from "node:crypto";

import {getApps, initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {logger} from "firebase-functions";
import {onDocumentCreated, onDocumentUpdated, onDocumentWritten} from "firebase-functions/v2/firestore";

if (getApps().length === 0) initializeApp();

const db = getFirestore();

async function sendPush(
  token: unknown,
  title: string,
  body: string,
  data: Record<string, string>,
  eventId: string,
  recipient: {
    userType: string;
    customerId?: string;
    ownerId?: string;
    driverId?: string;
    employeeId?: string;
  },
  saveNotification = true,
): Promise<void> {
  if (saveNotification) {
    const notificationId = createHash("sha256").update(eventId).digest("hex");
    try {
      await db.collection("notification").doc(notificationId).create({
        id: notificationId,
        type: data.type,
        userType: recipient.userType,
        title,
        description: body,
        orderId: data.orderId ?? "",
        customerId: recipient.customerId ?? "",
        ownerId: recipient.ownerId ?? "",
        driverId: recipient.driverId ?? "",
        employeeId: recipient.employeeId ?? "",
        senderId: data.senderId ?? "",
        isRead: false,
        createdAt: FieldValue.serverTimestamp(),
      });
    } catch (error) {
      if (!isAlreadyExists(error)) throw error;
      // A retry must still attempt FCM; an existing in-app row is not evidence
      // that the push was delivered.
    }
  }

  if (typeof token !== "string" || token.length === 0) return;
  const isNewOrder = data.isNewOrder === "true";
  let lastError: unknown;
  for (let attempt = 0; attempt < 3; attempt++) {
    try {
      await getMessaging().send({
        token,
        notification: {title, body},
        data: {
          ...data,
          title,
          body,
          click_action: "FLUTTER_NOTIFICATION_CLICK",
        },
        android: {
          notification: {
            channelId: isNewOrder ? "orders_channel" : "default_channel",
            sound: isNewOrder ? "order_sound" : "default",
          },
        },
        apns: {
          headers: {"apns-priority": "10"},
          payload: {
            aps: {
              sound: isNewOrder ? "order_sound.wav" : "default",
              contentAvailable: true,
            },
          },
        },
      });
      return;
    } catch (error) {
      lastError = error;
      if (isPermanentFcmError(error) || attempt === 2) break;
      await new Promise((resolve) => setTimeout(resolve, 250 * (2 ** attempt)));
    }
  }
  logger.warn("Push notification delivery failed after bounded retries.", {
    eventId,
    errorCode: errorCode(lastError),
  });
}

export const notifyRestaurantOfNewOrder = onDocumentCreated(
  "orders/{orderId}",
  async (event) => {
    const order = event.data?.data();
    const vendorId = order?.vendorId;
    if (typeof vendorId !== "string" || vendorId.length === 0) return;

    const vendor = await db.collection("vendors").doc(vendorId).get();
    const ownerId = vendor.get("ownerId");
    if (typeof ownerId !== "string" || ownerId.length === 0) return;

    const owner = await db.collection("owner").doc(ownerId).get();
    await sendPush(
      owner.get("fcmToken"),
      "New Order Request",
      `New Order Available #${String(event.params.orderId).slice(0, 4)}`,
      {
        type: "order",
        orderId: event.params.orderId,
        userType: "restaurant",
        isNewOrder: "true",
        senderId: typeof order?.customerId === "string" ? order.customerId : "",
      },
      event.id,
      {
        userType: "restaurant",
        ownerId,
      },
    );
  },
);

export const notifySupportChatRecipient = onDocumentCreated(
  "help_support_chat/{ticketId}/chats/{messageId}",
  async (event) => {
    const message = event.data?.data();
    const ticketId = event.params.ticketId;
    const ticket = await db.collection("help_support_chat").doc(ticketId).get();
    if (!ticket.exists || !message) return;

    const customerId = ticket.get("userId") ?? ticket.get("customerId");
    const employeeId = ticket.get("employeeId");
    const senderId = message.senderId;
    if (typeof customerId !== "string" || typeof senderId !== "string") return;

    if (senderId === customerId) {
      if (typeof employeeId !== "string" || employeeId.length === 0) return;
      const employee = await db.collection("admin").doc(employeeId).get();
      const customer = await db.collection("customers").doc(customerId).get();
      const name = `${text(customer.get("firstName"))} ${text(customer.get("lastName"))}`.trim();
      await sendPush(
        employee.get("fcmToken"),
        name || "Customer support",
        text(message.message),
        {
          type: "support_message",
          orderId: ticketId,
          ticketId,
          messageId: event.params.messageId,
          userType: "employee",
          senderId: customerId,
        },
        event.id,
        {
          userType: "employee",
          employeeId,
        },
        false,
      );
      return;
    }

    if (typeof employeeId !== "string" || senderId !== employeeId) return;
    const customer = await db.collection("customers").doc(customerId).get();
    await sendPush(
      customer.get("fcmToken"),
      "Support replied",
      text(message.message),
      {
        type: "support_message",
        orderId: ticketId,
        ticketId,
        messageId: event.params.messageId,
        userType: "user",
        senderId: employeeId,
      },
      event.id,
      {
        userType: "user",
        customerId,
      },
      false,
    );
  },
);

export const notifyOperationsOfNewDriver = onDocumentCreated(
  "driver/{driverId}",
  async (event) => {
    const driver = event.data?.data();
    if (!driver || driver.userType !== "driver") return;
    await notifySuperAdmins(
      event.id,
      "New driver registration",
      "A new driver account is awaiting review.",
      {type: "document", driverId: event.params.driverId, userType: "employee"},
    );
  },
);

export const notifyOperationsOfNewRestaurantOwner = onDocumentCreated(
  "owner/{ownerId}",
  async (event) => {
    const owner = event.data?.data();
    if (!owner || owner.userType !== "owner") return;
    await notifySuperAdmins(
      event.id,
      "New restaurant registration",
      "A new restaurant account is awaiting review.",
      {type: "document", ownerId: event.params.ownerId, userType: "employee"},
    );
  },
);

export const notifyOperationsOfWithdrawal = onDocumentCreated(
  "withdrawal_history/{withdrawalId}",
  async (event) => {
    const withdrawal = event.data?.data();
    if (!withdrawal || withdrawal.paymentStatus !== "Pending") return;
    const type = withdrawal.type;
    if (type !== "restaurant" && type !== "driver") return;
    const accountId = type === "restaurant" ? withdrawal.ownerId : withdrawal.driverId;
    if (typeof accountId !== "string" || accountId.length === 0) return;

    await notifySuperAdmins(
      event.id,
      "New withdrawal request",
      `A ${type} requested a withdrawal of ${text(withdrawal.amount)}.`,
      {
        type: "withdraw",
        orderId: event.params.withdrawalId,
        senderId: accountId,
        userType: "employee",
      },
    );
  },
);

export const notifyWithdrawalStatusChange = onDocumentUpdated(
  "withdrawal_history/{withdrawalId}",
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after || before.paymentStatus === after.paymentStatus) return;
    if (before.paymentStatus !== "Pending" ||
      (after.paymentStatus !== "Complete" && after.paymentStatus !== "Rejected")) return;

    const type = after.type;
    if (type !== "restaurant" && type !== "driver") return;
    const accountId = type === "restaurant" ? after.ownerId : after.driverId;
    if (typeof accountId !== "string" || accountId.length === 0) return;
    const account = await db.collection(type === "restaurant" ? "owner" : "driver").doc(accountId).get();
    const rejected = after.paymentStatus === "Rejected";
    const title = rejected ? "Withdrawal request rejected" : "Withdrawal request completed";
    const reason = rejected ? ` Reason: ${text(after.adminNote).slice(0, 200)}` : "";
    await sendPush(
      account.get("fcmToken"),
      title,
      rejected
        ? `Your withdrawal request for ${text(after.amount)} was rejected.${reason}`
        : `Your withdrawal request for ${text(after.amount)} has been completed.`,
      {
        type: "withdraw",
        orderId: event.params.withdrawalId,
        senderId: "",
        userType: type,
      },
      event.id,
      type === "restaurant" ? {userType: type, ownerId: accountId} : {userType: type, driverId: accountId},
    );
  },
);

export const notifyRecipientOfReview = onDocumentWritten(
  "review_customer/{reviewId}",
  async (event) => {
    const change = event.data;
    const review = change?.after.data();
    if (!review) return;
    const previousReview = change?.before.exists ? change.before.data() : undefined;
    if (previousReview?.type === review.type) return;
    if (review.type !== "driver" && review.type !== "restaurant") return;

    const orderId = review.orderId;
    const customerId = review.customerId;
    if (typeof orderId !== "string" || typeof customerId !== "string") return;

    const order = await db.collection("orders").doc(orderId).get();
    if (!order.exists || order.get("customerId") !== customerId) return;
    const status = order.get("customerStatus") ?? order.get("orderStatus");
    if (status !== "completed" && status !== "order_complete") return;

    const customer = await db.collection("customers").doc(customerId).get();
    const customerName = `${text(customer.get("firstName"))} ${text(customer.get("lastName"))}`.trim();
    const rating = text(review.rating);
    const isDriverReview = review.type === "driver";

    let recipient: FirebaseFirestore.DocumentSnapshot;
    let userType: string;
    let recipientId: string;
    if (isDriverReview) {
      const driverId = order.get("driverId");
      if (typeof driverId !== "string" || driverId.length === 0) return;
      if (review.driverId && review.driverId !== driverId) return;
      recipientId = driverId;
      userType = "driver";
      recipient = await db.collection("driver").doc(driverId).get();
    } else {
      const vendorId = order.get("vendorId");
      if (typeof vendorId !== "string" || vendorId.length === 0) return;
      if (review.vendorId && review.vendorId !== vendorId) return;
      const vendor = await db.collection("vendors").doc(vendorId).get();
      const ownerId = vendor.get("ownerId");
      if (typeof ownerId !== "string" || ownerId.length === 0) return;
      recipientId = ownerId;
      userType = "restaurant";
      recipient = await db.collection("owner").doc(ownerId).get();
    }

    await sendPush(
      recipient.get("fcmToken"),
      "New Review Received",
      `${customerName || "A customer"} gave a ${rating} star review.`,
      {
        type: "review",
        orderId,
        senderId: customerId,
        recipientId,
        userType,
      },
      `review:${event.params.reviewId}:${review.type}`,
      isDriverReview
        ? {userType, driverId: recipientId}
        : {userType, ownerId: recipientId},
    );
  },
);

async function notifySuperAdmins(
  eventId: string,
  title: string,
  body: string,
  data: Record<string, string>,
): Promise<void> {
  const admins = await db.collection("admin")
    .where("isActive", "==", true)
    .where("roleId", "==", "e6b30c67-8bcf-4971-aaf7-b5e23284b77b")
    .limit(20)
    .get();
  await Promise.all(admins.docs.map((admin) => sendPush(
    admin.get("fcmToken"),
    title,
    body,
    data,
    `${eventId}:${admin.id}`,
    {userType: "employee", employeeId: admin.id},
  )));
}

function isAlreadyExists(error: unknown): boolean {
  if (typeof error !== "object" || error === null || !("code" in error)) return false;
  return error.code === 6 || error.code === "6" || error.code === "already-exists";
}

function isPermanentFcmError(error: unknown): boolean {
  const code = errorCode(error);
  return [
    "messaging/invalid-registration-token",
    "messaging/registration-token-not-registered",
    "messaging/invalid-argument",
  ].includes(code);
}

function errorCode(error: unknown): string {
  if (typeof error !== "object" || error === null || !("code" in error)) return "unknown";
  const code = error.code;
  return typeof code === "string" || typeof code === "number" ? String(code).slice(0, 64) : "unknown";
}

function text(value: unknown): string {
  return typeof value === "string" ? value.trim() : "";
}
