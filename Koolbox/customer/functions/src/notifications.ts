import {createHash} from "node:crypto";

import {getApps, initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {logger} from "firebase-functions";
import {onDocumentCreated, onDocumentWritten} from "firebase-functions/v2/firestore";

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
      if (isAlreadyExists(error)) return;
      throw error;
    }
  }

  if (typeof token !== "string" || token.length === 0) return;
  try {
    const isNewOrder = data.isNewOrder === "true";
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
  } catch {
    logger.warn("Push notification delivery failed.", {eventId});
  }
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

function isAlreadyExists(error: unknown): boolean {
  if (typeof error !== "object" || error === null || !("code" in error)) return false;
  return error.code === 6 || error.code === "6" || error.code === "already-exists";
}

function text(value: unknown): string {
  return typeof value === "string" ? value.trim() : "";
}
