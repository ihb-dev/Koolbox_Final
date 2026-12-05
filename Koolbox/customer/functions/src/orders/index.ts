import {createHash, randomInt} from "node:crypto";

import {getApps, initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {logger} from "firebase-functions";
import {HttpsError, onCall} from "firebase-functions/v2/https";

import {formatMinorAmount, parseBalanceMinor, requireIdempotencyKey} from "../wallet/validation";
import {
  applyOrderAction,
  assertActionIdempotencyReplay,
  initialOrderLifecycle,
  OrderAction,
  OrderActor,
  OrderLifecycleError,
  legacyAdminOrderStatus,
  updateDriverActiveOrderIds,
} from "./lifecycle";
import {decrementSubscriptionQuota} from "../subscription_quota";

if (getApps().length === 0) initializeApp();

const db = getFirestore();

function moneyMinor(value: unknown): number {
  if (typeof value !== "string" && typeof value !== "number") throw new Error("invalid-amount");
  const parsed = Number(value);
  if (!Number.isFinite(parsed) || parsed < 0) throw new Error("invalid-amount");
  const minor = Math.round(parsed * 100);
  if (!Number.isSafeInteger(minor) || Math.abs(parsed * 100 - minor) > 0.000001) {
    throw new Error("invalid-amount");
  }
  return minor;
}

function safeList(value: unknown): Array<Record<string, unknown>> {
  return Array.isArray(value) ? value.filter((item): item is Record<string, unknown> =>
    item !== null && typeof item === "object") : [];
}

function haversineMinor(from: unknown, to: unknown): number {
  if (!from || typeof from !== "object" || !to || typeof to !== "object") {
    throw new HttpsError("failed-precondition", "Delivery location is not configured.");
  }
  const a = from as Record<string, unknown>;
  const b = to as Record<string, unknown>;
  const lat1 = Number(a.latitude);
  const lon1 = Number(a.longitude);
  const lat2 = Number(b.latitude);
  const lon2 = Number(b.longitude);
  if (![lat1, lon1, lat2, lon2].every(Number.isFinite) ||
    Math.abs(lat1) > 90 || Math.abs(lat2) > 90 ||
    Math.abs(lon1) > 180 || Math.abs(lon2) > 180) {
    throw new HttpsError("failed-precondition", "Delivery location is invalid.");
  }
  const radians = (value: number) => value * Math.PI / 180;
  const dLat = radians(lat2 - lat1);
  const dLon = radians(lon2 - lon1);
  const h = Math.sin(dLat / 2) ** 2 +
    Math.cos(radians(lat1)) * Math.cos(radians(lat2)) * Math.sin(dLon / 2) ** 2;
  return 2 * 6371 * Math.asin(Math.sqrt(h)) * 1000;
}

function coordinates(value: unknown): {latitude: number; longitude: number} | null {
  if (!value || typeof value !== "object") return null;
  const location = value as Record<string, unknown>;
  const latitude = Number(location.latitude);
  const longitude = Number(location.longitude);
  if (!Number.isFinite(latitude) || !Number.isFinite(longitude) ||
    Math.abs(latitude) > 90 || Math.abs(longitude) > 180) return null;
  return {latitude, longitude};
}

function isInsideZone(
  location: {latitude: number; longitude: number},
  area: unknown,
): boolean {
  if (!Array.isArray(area) || area.length < 3) return false;
  const polygon = area.map(coordinates);
  if (polygon.some((point) => point === null)) return false;
  let crossings = 0;
  for (let index = 0; index < polygon.length; index++) {
    const current = polygon[index]!;
    const next = polygon[(index + 1) % polygon.length]!;
    if ((current.latitude <= location.latitude && next.latitude > location.latitude) ||
      (current.latitude > location.latitude && next.latitude <= location.latitude)) {
      const intersection = current.longitude +
        ((location.latitude - current.latitude) * (next.longitude - current.longitude)) /
        (next.latitude - current.latitude);
      if (location.longitude < intersection) crossings++;
    }
  }
  return crossings % 2 === 1;
}

function actionReason(action: OrderAction, value: unknown): string {
  const needsReason = action === "restaurant_reject" || action === "restaurant_cancel" ||
    action === "driver_report_failed" || action === "customer_cancel" || action === "operator_dispute_cash" ||
    action === "operator_resolve_dispute";
  if (needsReason) {
    if (typeof value !== "string" || value.trim().length < 5 || value.trim().length > 500) {
      throw new HttpsError("invalid-argument", "A reason of 5 to 500 characters is required.");
    }
    return value.trim();
  }
  return typeof value === "string" && value.trim().length > 0
    ? value.trim().slice(0, 500)
    : action.replaceAll("_", " ");
}

function isOperator(token: Record<string, unknown> | undefined): boolean {
  return token?.orderAdmin === true || token?.orderOperator === true;
}

function actionFingerprint(data: Record<string, unknown>): string {
  return createHash("sha256").update(JSON.stringify({
    orderId: data.orderId,
    action: data.action,
    driverId: data.driverId ?? null,
    failureReason: data.failureReason ?? null,
    resolution: data.resolution ?? null,
    reason: data.reason ?? null,
    deliveryOtp: data.deliveryOtp ?? null,
  })).digest("hex");
}

function lifecycleHttpsError(error: unknown): never {
  if (error instanceof HttpsError) throw error;
  if (error instanceof OrderLifecycleError) {
    throw new HttpsError(error.code as "permission-denied", error.message);
  }
  throw error;
}

async function performOrderAction(request: {
  auth: {uid: string; token: Record<string, unknown>} | null;
  data: Record<string, unknown>;
}) {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to continue.");
  const orderId = request.data.orderId;
  const action = request.data.action;
  if (typeof orderId !== "string" || orderId.length < 1 || orderId.length > 128 ||
    typeof action !== "string") {
    throw new HttpsError("invalid-argument", "Invalid order action.");
  }
  const supportedActions: OrderAction[] = [
    "restaurant_accept",
    "restaurant_reject",
    "restaurant_cancel",
    "restaurant_ready",
    "restaurant_complete_takeaway",
    "assign_driver",
    "driver_accept",
    "driver_reject",
    "driver_pickup",
    "driver_report_delivery",
    "driver_report_failed",
    "driver_report_cash",
    "customer_confirm_receipt",
    "customer_cancel",
    "operator_dispute_cash",
    "operator_confirm_cash",
    "operator_resolve_dispute",
  ];
  if (!supportedActions.includes(action as OrderAction)) {
    throw new HttpsError("invalid-argument", "Unsupported order action.");
  }
  if (action === "driver_report_failed" &&
    !["failed_delivery", "customer_unavailable", "customer_refused"].includes(String(request.data.failureReason))) {
    throw new HttpsError("invalid-argument", "A supported delivery failure reason is required.");
  }
  if (action === "operator_resolve_dispute" &&
    !["confirm_delivery", "confirm_cash", "mark_not_delivered"].includes(String(request.data.resolution))) {
    throw new HttpsError("invalid-argument", "A supported dispute resolution is required.");
  }

  let operationId: string;
  try {
    operationId = requireIdempotencyKey(request.data.idempotencyKey);
  } catch {
    throw new HttpsError("invalid-argument", "A valid idempotency key is required.");
  }
  const actorId = request.auth.uid;
  const actionName = action as OrderAction;
  const reason = actionReason(actionName, request.data.reason);
  const fingerprint = actionFingerprint(request.data);
  const orderRef = db.collection("orders").doc(orderId);
  const operationRef = db.collection("order_action_operations").doc(operationId);
  const eventRef = orderRef.collection("events").doc(operationId);
  const actorIsOperator = isOperator(request.auth.token);

  const result = await db.runTransaction(async (transaction) => {
    const [existing, orderSnapshot] = await Promise.all([
      transaction.get(operationRef),
      transaction.get(orderRef),
    ]);
    if (existing.exists) {
      try {
        assertActionIdempotencyReplay(existing.data() ?? {}, {
          actorId,
          orderId,
          fingerprint,
        });
      } catch {
        throw new HttpsError("already-exists", "Idempotency key was reused with different action details.");
      }
      return {
        duplicate: true,
        customerId: orderSnapshot.get("customerId") as string,
        assignedDriverId: undefined,
      };
    }
    if (!orderSnapshot.exists) throw new HttpsError("not-found", "Order was not found.");
    const order = orderSnapshot.data() ?? {};
    let deliverySecretSnapshot: FirebaseFirestore.DocumentSnapshot | undefined;
    let legacySecretSnapshot: FirebaseFirestore.DocumentSnapshot | undefined;
    if (actionName === "assign_driver" && typeof order.otp === "string") {
      legacySecretSnapshot = await transaction.get(db.collection("order_delivery_secrets").doc(orderId));
    }
    if (action === "driver_report_delivery") {
      const submittedOtp = request.data.deliveryOtp;
      if (typeof submittedOtp !== "string" || !/^\d{4}$/.test(submittedOtp)) {
        throw new HttpsError("invalid-argument", "Enter the four-digit delivery code.");
      }
      const secretRef = db.collection("order_delivery_secrets").doc(orderId);
      deliverySecretSnapshot = await transaction.get(secretRef);
      const expectedOtp = deliverySecretSnapshot.exists
        ? deliverySecretSnapshot.get("otp")
        : order.otp; // Legacy orders stored their code on the order document.
      if (typeof expectedOtp !== "string" || expectedOtp !== submittedOtp) {
        throw new HttpsError("permission-denied", "The delivery code is invalid.");
      }
    }
    const roleByAction: Record<OrderAction, OrderActor["role"]> = {
      restaurant_accept: "restaurant",
      restaurant_reject: "restaurant",
      restaurant_cancel: "restaurant",
      restaurant_ready: "restaurant",
      restaurant_complete_takeaway: "restaurant",
      assign_driver: "operator",
      driver_accept: "driver",
      driver_reject: "driver",
      driver_pickup: "driver",
      driver_report_delivery: "driver",
      driver_report_failed: "driver",
      driver_report_cash: "driver",
      customer_confirm_receipt: "customer",
      customer_cancel: "customer",
      operator_dispute_cash: "operator",
      operator_confirm_cash: "operator",
      operator_resolve_dispute: "operator",
    };
    let role = roleByAction[actionName];
    if (actionName === "assign_driver") {
      // Operators may assign any verified online driver; restaurant owners may
      // assign only their own (self-delivery) drivers, verified below.
      role = actorIsOperator ? "operator" : "restaurant";
    }
    if (role === "operator" && !actorIsOperator) {
      throw new HttpsError("permission-denied", "Authorized operator permission is required.");
    }
    const actor: OrderActor = {uid: actorId, role};

    let vendorSnapshot: FirebaseFirestore.DocumentSnapshot | undefined;
    let ownerSnapshot: FirebaseFirestore.DocumentSnapshot | undefined;
    let driverSnapshot: FirebaseFirestore.DocumentSnapshot | undefined;
    let restaurantOwnerId: string | undefined;
    if (role === "restaurant") {
      if (typeof order.vendorId !== "string") throw new HttpsError("failed-precondition", "Order restaurant is invalid.");
      vendorSnapshot = await transaction.get(db.collection("vendors").doc(order.vendorId));
      if (!vendorSnapshot.exists || vendorSnapshot.get("ownerId") !== actorId) {
        throw new HttpsError("permission-denied", "Only the restaurant owner can update this order.");
      }
      ownerSnapshot = await transaction.get(db.collection("owner").doc(actorId));
      if (!ownerSnapshot.exists || ownerSnapshot.get("active") !== true || ownerSnapshot.get("isVerified") !== true ||
        (typeof ownerSnapshot.get("vendorId") === "string" && ownerSnapshot.get("vendorId") !== order.vendorId)) {
        throw new HttpsError("permission-denied", "An active verified restaurant account is required.");
      }
      restaurantOwnerId = actorId;
    } else if (role === "driver") {
      if (order.driverId !== actorId) throw new HttpsError("permission-denied", "This order is not assigned to you.");
      driverSnapshot = await transaction.get(db.collection("driver").doc(actorId));
      if (!driverSnapshot.exists || driverSnapshot.get("active") !== true ||
        driverSnapshot.get("isVerified") !== true) {
        throw new HttpsError("permission-denied", "An active verified driver account is required.");
      }
      if (actionName === "driver_accept" && order.paymentStatus !== "paid" &&
        (order.paymentType === "cash_on_delivery" || order.paymentType === "Cash on Delivery")) {
        let requiredMinor: number;
        let walletMinor: number;
        try {
          requiredMinor = moneyMinor(order.totalAmount);
          walletMinor = parseBalanceMinor(driverSnapshot.get("walletAmount") ?? "0");
        } catch {
          throw new HttpsError("failed-precondition", "The COD order or driver wallet balance is invalid.");
        }
        if (walletMinor < requiredMinor) {
          throw new HttpsError("failed-precondition", "The driver wallet does not meet the COD order minimum.");
        }
      }
      if (typeof order.vendorId !== "string" || order.vendorId.length === 0) {
        throw new HttpsError("failed-precondition", "Order restaurant is invalid.");
      }
      vendorSnapshot = await transaction.get(db.collection("vendors").doc(order.vendorId));
      if (!vendorSnapshot.exists) {
        throw new HttpsError("failed-precondition", "Order restaurant owner is unavailable.");
      }
      const ownerId = vendorSnapshot.get("ownerId");
      if (typeof ownerId !== "string" || ownerId.length === 0) {
        throw new HttpsError("failed-precondition", "Order restaurant owner is unavailable.");
      }
      restaurantOwnerId = ownerId;
    }

    let assignedDriver: FirebaseFirestore.DocumentSnapshot | undefined;
    let customerSnapshot: FirebaseFirestore.DocumentSnapshot | undefined;
    const customerId = order.customerId;
    if (typeof customerId !== "string") throw new HttpsError("failed-precondition", "Order customer is invalid.");
    if (actionName === "assign_driver" || actionName === "customer_cancel" ||
      actionName === "restaurant_reject" || actionName === "restaurant_cancel" ||
      actionName === "operator_resolve_dispute") {
      customerSnapshot = await transaction.get(db.collection("customers").doc(customerId));
    }
    if (actionName === "customer_cancel" && order.customerId !== actorId) {
      throw new HttpsError("permission-denied", "Only the customer can cancel this order.");
    }
    if (actionName === "assign_driver") {
      const driverId = request.data.driverId;
      if (typeof driverId !== "string" || driverId.length < 1 || driverId.length > 128) {
        throw new HttpsError("invalid-argument", "A valid driver is required.");
      }
      assignedDriver = await transaction.get(db.collection("driver").doc(driverId));
      if (!assignedDriver.exists) {
        throw new HttpsError("failed-precondition", "The selected driver is not available.");
      }
      const currentDriverOrders = assignedDriver.get("activeOrderIds");
      if (assignedDriver.get("active") !== true ||
        assignedDriver.get("isVerified") !== true || assignedDriver.get("isOnline") !== true ||
        assignedDriver.get("status") !== "free" ||
        (Array.isArray(currentDriverOrders) && currentDriverOrders.length > 0)) {
        throw new HttpsError("failed-precondition", "The selected driver is not available.");
      }
      if (role === "restaurant" && assignedDriver.get("vendorId") !== order.vendorId) {
        throw new HttpsError("permission-denied", "You can only assign drivers from your restaurant.");
      }
    }

    let transition;
    try {
      transition = applyOrderAction(order, actionName, actor, {
        now: new Date(),
        reason,
        driverId: typeof request.data.driverId === "string" ? request.data.driverId : undefined,
        failureReason: request.data.failureReason as
          "failed_delivery" | "customer_unavailable" | "customer_refused" | undefined,
        resolution: request.data.resolution as
          "confirm_delivery" | "confirm_cash" | "mark_not_delivered" | undefined,
      });
    } catch (error) {
      lifecycleHttpsError(error);
    }

    const terminalOrderStatus = transition.patch.orderStatus;
    const terminalDriverId = (terminalOrderStatus === "completed" || terminalOrderStatus === "cancelled") &&
      typeof order.driverId === "string" && order.driverId.length > 0
      ? order.driverId
      : undefined;
    let terminalDriverSnapshot: FirebaseFirestore.DocumentSnapshot | undefined;
    if (terminalDriverId) {
      terminalDriverSnapshot = driverSnapshot?.id === terminalDriverId
        ? driverSnapshot
        : await transaction.get(db.collection("driver").doc(terminalDriverId));
    }

    let remainingOrdersAfterAcceptance: string | null = null;
    if (actionName === "restaurant_accept" && ownerSnapshot) {
      const subscriptionSettings = await transaction.get(db.collection("settings").doc("constant"));
      try {
        remainingOrdersAfterAcceptance = decrementSubscriptionQuota(
          subscriptionSettings.get("isSubscriptionEnable"),
          ownerSnapshot.get("subscriptionPlanId"),
          ownerSnapshot.get("remainingOrders"),
          {expiresAt: ownerSnapshot.get("subscriptionExpiryDate")},
        );
      } catch (error) {
        const code = error instanceof Error ? error.message : "invalid-subscription-quota";
        if (code === "subscription-quota-exhausted") {
          throw new HttpsError("failed-precondition", "The restaurant has used all orders included in its subscription.");
        }
        if (code === "subscription-expired" || code === "subscription-plan-required") {
          throw new HttpsError("failed-precondition", "An active restaurant subscription is required to accept orders.");
        }
        throw new HttpsError("failed-precondition", "Restaurant subscription quota is invalid.");
      }
    }

    if (transition.refundWallet) {
      if (!customerSnapshot) customerSnapshot = await transaction.get(db.collection("customers").doc(customerId));
      if (!customerSnapshot.exists) throw new HttpsError("not-found", "Customer wallet was not found.");
      const refundMinor = moneyMinor(order.totalAmount);
      let balanceMinor: number;
      try {
        balanceMinor = parseBalanceMinor(customerSnapshot.get("walletAmount") ?? "0");
      } catch {
        throw new HttpsError("failed-precondition", "Customer wallet balance is invalid.");
      }
      const nextBalance = balanceMinor + refundMinor;
      if (!Number.isSafeInteger(nextBalance)) {
        throw new HttpsError("failed-precondition", "Customer wallet balance is too large.");
      }
      transaction.update(customerSnapshot.ref, {walletAmount: formatMinorAmount(nextBalance)});
      transaction.create(db.collection("wallet_transaction").doc(`${operationId}_refund`), {
        id: `${operationId}_refund`,
        transactionId: operationId,
        orderId,
        userId: customerId,
        amount: formatMinorAmount(refundMinor),
        amountMinor: refundMinor,
        isCredit: true,
        type: "user",
        paymentType: "wallet_order_refund",
        note: `Wallet refund for order ${orderId}`,
        createdDate: FieldValue.serverTimestamp(),
        balanceAfterMinor: nextBalance,
      });
    }

    if (remainingOrdersAfterAcceptance !== null && ownerSnapshot) {
      transaction.update(ownerSnapshot.ref, {remainingOrders: remainingOrdersAfterAcceptance});
    }

    if (actionName === "assign_driver" && assignedDriver) {
      const driverState = updateDriverActiveOrderIds(
        assignedDriver.get("activeOrderIds"), orderId, "assign",
      );
      transaction.update(assignedDriver.ref, {
        activeOrderIds: driverState.activeOrderIds,
        status: driverState.status,
      });
    } else if ((actionName === "driver_reject" || actionName === "driver_report_delivery") && driverSnapshot) {
      const driverState = updateDriverActiveOrderIds(
        driverSnapshot.get("activeOrderIds"), orderId, "remove",
      );
      transaction.update(driverSnapshot.ref, {
        activeOrderIds: driverState.activeOrderIds,
        status: driverState.status,
      });
    }
    if (terminalDriverSnapshot?.exists) {
      const driverState = updateDriverActiveOrderIds(
        terminalDriverSnapshot.get("activeOrderIds"), orderId, "remove",
      );
      transaction.update(terminalDriverSnapshot.ref, {
        activeOrderIds: driverState.activeOrderIds,
        status: driverState.status,
      });
    }
    const orderPatch: Record<string, unknown> = {
      ...transition.patch,
      adminStatus: legacyAdminOrderStatus({...order, ...transition.patch}),
    };
    if (actionName === "assign_driver" && typeof order.otp === "string") {
      if (!legacySecretSnapshot?.exists) {
        transaction.create(db.collection("order_delivery_secrets").doc(orderId), {
          orderId,
          customerId,
          otp: order.otp,
          createdAt: FieldValue.serverTimestamp(),
        });
      }
      orderPatch.otp = FieldValue.delete();
    }
    transaction.update(orderRef, orderPatch);
    if (deliverySecretSnapshot?.exists) {
      transaction.delete(deliverySecretSnapshot.ref);
    }
    transaction.create(eventRef, {
      id: operationId,
      actorId,
      actorRole: role,
      action: actionName,
      reason,
      createdAt: FieldValue.serverTimestamp(),
    });
    const notificationRef = db.collection("notification").doc(
      createHash("sha256").update(`${operationId}:${customerId}`).digest("hex"),
    );
    const notificationTitle = actionName.startsWith("operator_") ||
      actionName === "restaurant_reject" || actionName === "restaurant_cancel" || actionName === "customer_cancel"
      ? "Order status updated"
      : "Order progress updated";
    transaction.create(notificationRef, {
      id: notificationRef.id,
      type: "order",
      userType: "user",
      customerId,
      title: notificationTitle,
      description: "Your order information has been updated.",
      isRead: false,
      transactionId: orderId,
      createdAt: FieldValue.serverTimestamp(),
    });

    const assignedDriverId = actionName === "assign_driver" && typeof request.data.driverId === "string"
      ? request.data.driverId
      : undefined;
    const readyDriverId = actionName === "restaurant_ready" &&
      typeof order.driverId === "string" && order.driverId.length > 0
      ? order.driverId
      : undefined;
    const driverIdToNotify = assignedDriverId ?? readyDriverId;
    if (driverIdToNotify) {
      const driverNotificationId = createHash("sha256")
        .update(`${operationId}:driver:${driverIdToNotify}`)
        .digest("hex");
      const isNewAssignment = assignedDriverId !== undefined;
      transaction.create(db.collection("notification").doc(driverNotificationId), {
        id: driverNotificationId,
        type: "order",
        userType: "driver",
        driverId: driverIdToNotify,
        title: isNewAssignment ? "New delivery assignment" : "Order ready for pickup",
        description: isNewAssignment
          ? "A new Koolbox delivery order is assigned to you."
          : "The restaurant has marked your assigned order ready for pickup.",
        isRead: false,
        transactionId: orderId,
        createdAt: FieldValue.serverTimestamp(),
      });
    }

    if (role === "driver" && restaurantOwnerId) {
      const ownerNotificationId = createHash("sha256")
        .update(`${operationId}:restaurant:${restaurantOwnerId}`)
        .digest("hex");
      transaction.create(db.collection("notification").doc(ownerNotificationId), {
        id: ownerNotificationId,
        type: "order",
        userType: "restaurant",
        ownerId: restaurantOwnerId,
        title: "Delivery order updated",
        description: "The assigned driver updated the delivery status.",
        isRead: false,
        transactionId: orderId,
        createdAt: FieldValue.serverTimestamp(),
      });
    }

    transaction.create(operationRef, {
      id: operationId,
      orderId,
      actorId,
      action: actionName,
      fingerprint,
      createdAt: FieldValue.serverTimestamp(),
    });
    return {
      duplicate: false,
      customerId,
      assignedDriverId,
      readyDriverId,
      restaurantOwnerId: role === "driver" ? restaurantOwnerId : undefined,
    };
  });

  if (!result.duplicate) {
    const status = actionName.startsWith("operator_") || actionName === "restaurant_reject" ||
      actionName === "restaurant_cancel" || actionName === "customer_cancel"
      ? "Order status updated"
      : "Order progress updated";
    await sendOrderNotification(result.customerId, status, "Your order information has been updated.", orderId);
    if (result.assignedDriverId) {
      await sendOrderNotification(
        result.assignedDriverId,
        "New delivery assignment",
        "A new Koolbox delivery order is assigned to you.",
        orderId,
        "driver",
        true,
      );
    } else if (result.readyDriverId) {
      await sendOrderNotification(
        result.readyDriverId,
        "Order ready for pickup",
        "The restaurant has marked your assigned order ready for pickup.",
        orderId,
        "driver",
      );
    }
    if (result.restaurantOwnerId) {
      await sendOrderNotification(
        result.restaurantOwnerId,
        "Delivery order updated",
        "The assigned driver updated the delivery status.",
        orderId,
        "restaurant",
      );
    }
  }
  return {orderId, duplicate: result.duplicate};
}

async function sendOrderNotification(
  userId: string,
  title: string,
  body: string,
  orderId: string,
  recipientType: "user" | "driver" | "restaurant" = "user",
  isNewOrder = false,
): Promise<void> {
  try {
    const collection = recipientType === "driver" ? "driver" : recipientType === "restaurant" ? "owner" : "customers";
    const recipient = await db.collection(collection).doc(userId).get();
    const token = recipient.get("fcmToken");
    if (typeof token !== "string" || token.length === 0) return;
    let lastError: unknown;
    for (let attempt = 0; attempt < 3; attempt++) {
      try {
        await getMessaging().send({
          token,
          notification: {title, body},
          data: {
            type: "order",
            orderId,
            transactionId: orderId,
            userType: recipientType,
            isNewOrder: isNewOrder ? "true" : "false",
          },
          android: {
            notification: {
              channelId: isNewOrder ? "orders_channel" : "default_channel",
              sound: isNewOrder ? "order_sound" : "default",
            },
          },
          apns: {
            payload: {
              aps: {
                alert: {title, body},
                sound: isNewOrder ? "order_sound.wav" : "default",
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
    logger.warn("Order notification failed after bounded retries.", {
      orderId,
      recipientType,
      errorCode: errorCode(lastError),
    });
  } catch (error) {
    logger.warn("Order notification failed before delivery.", {
      orderId,
      recipientType,
      errorCode: errorCode(error),
    });
  }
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

export const createOrder = onCall({enforceAppCheck: true}, async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to place an order.");

  const paymentType = request.data?.paymentType;
  if (paymentType !== "cash_on_delivery" && paymentType !== "wallet") {
    throw new HttpsError("invalid-argument", "Unsupported payment method.");
  }
  let operationId: string;
  let deliveryType: string;
  let tipMinor = 0;
  let couponCode = "";
  let deliveryInstruction = "";
  let cookingInstruction = "";
  try {
    operationId = requireIdempotencyKey(request.data?.idempotencyKey);
    deliveryType = request.data?.deliveryType;
    if (deliveryType !== "take_away" && deliveryType !== "home_delivery") {
      throw new Error("invalid-delivery-type");
    }
    if (deliveryType === "home_delivery" && (!request.data?.customerAddress ||
      typeof request.data.customerAddress !== "object")) {
      throw new Error("invalid-argument");
    }
    const rawTipMinor = request.data?.tipMinor ?? 0;
    if (!Number.isSafeInteger(rawTipMinor) || rawTipMinor < 0 || rawTipMinor > 50_000) {
      throw new Error("invalid-amount");
    }
    tipMinor = rawTipMinor;
    const rawCouponCode = request.data?.couponCode;
    if (rawCouponCode !== undefined && rawCouponCode !== null &&
      (typeof rawCouponCode !== "string" || rawCouponCode.trim().length > 64)) {
      throw new Error("invalid-coupon");
    }
    couponCode = typeof rawCouponCode === "string" ? rawCouponCode.trim() : "";
    const rawDeliveryInstruction = request.data?.deliveryInstruction ?? "";
    const rawCookingInstruction = request.data?.cookingInstruction ?? "";
    if (typeof rawDeliveryInstruction !== "string" || rawDeliveryInstruction.length > 500 ||
      typeof rawCookingInstruction !== "string" || rawCookingInstruction.length > 500) {
      throw new Error("invalid-instruction");
    }
    deliveryInstruction = rawDeliveryInstruction;
    cookingInstruction = rawCookingInstruction;
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    throw new HttpsError("invalid-argument", error instanceof Error ? error.message : "Invalid order.");
  }
  const items = safeList(request.data?.items);
  if (items.length === 0 || items.length > 100) {
    throw new HttpsError("invalid-argument", "The cart is empty or too large.");
  }

  const customerId = request.auth.uid;
  const operationRef = db.collection("order_operations").doc(operationId);
  const customerRef = db.collection("customers").doc(customerId);
  const requestFingerprint = createHash("sha256").update(JSON.stringify({
    paymentType,
    deliveryType,
    items,
    addressId: request.data?.customerAddress?.id ?? null,
    couponCode,
    tipMinor,
    deliveryInstruction,
    cookingInstruction,
  })).digest("hex");

  const result = await db.runTransaction(async (transaction) => {
    const [existing, customer] = await Promise.all([
      transaction.get(operationRef),
      transaction.get(customerRef),
    ]);
    if (existing.exists) {
      if (existing.get("customerId") !== customerId) {
        throw new HttpsError("already-exists", "Idempotency key has already been used.");
      }
      if (existing.get("requestFingerprint") !== requestFingerprint) {
        throw new HttpsError("already-exists", "Idempotency key was reused with different order details.");
      }
      return {
        duplicate: true,
        orderId: existing.get("orderId") as string,
        amountMinor: existing.get("amountMinor") as number,
        paymentState: paymentType === "wallet" ? "paid" : "unpaid",
        customerId,
      };
    }
    if (!customer.exists || customer.get("isActive") === false) {
      throw new HttpsError("permission-denied", "An active customer account is required.");
    }

    const vendorId = items[0].vendorId;
    if (typeof vendorId !== "string" || vendorId.length === 0) {
      throw new HttpsError("invalid-argument", "Missing restaurant.");
    }
    if (items.some((item) => item.vendorId !== vendorId)) {
      throw new HttpsError("invalid-argument", "The cart contains multiple restaurants.");
    }

    const vendorRef = db.collection("vendors").doc(vendorId);
    const vendor = await transaction.get(vendorRef);
    if (!vendor.exists || vendor.get("active") !== true) {
      throw new HttpsError("failed-precondition", "Restaurant is unavailable.");
    }

    let customerAddress: Record<string, unknown> | null = null;
    let orderZoneId: string | null = null;
    if (deliveryType === "home_delivery") {
      const requestedAddressId = request.data?.customerAddress?.id;
      const savedAddresses = customer.get("customerAddresses");
      if (typeof requestedAddressId !== "string" || !Array.isArray(savedAddresses)) {
        throw new HttpsError("failed-precondition", "Select a saved delivery address.");
      }
      const savedAddress = savedAddresses.find((address) =>
        address !== null && typeof address === "object" &&
        (address as Record<string, unknown>).id === requestedAddressId);
      if (!savedAddress || typeof savedAddress !== "object") {
        throw new HttpsError("permission-denied", "The delivery address does not belong to this customer.");
      }
      customerAddress = savedAddress as Record<string, unknown>;
      const customerLocation = coordinates(customerAddress.location);
      const vendorLocation = coordinates(vendor.get("address")?.location);
      if (!customerLocation || !vendorLocation) {
        throw new HttpsError("failed-precondition", "Delivery location is invalid.");
      }
      const zones = await transaction.get(db.collection("zones").where("status", "==", true));
      const matchingZone = zones.docs.find((zone) =>
        isInsideZone(customerLocation, zone.get("area")) &&
        isInsideZone(vendorLocation, zone.get("area")));
      if (!matchingZone) {
        throw new HttpsError("failed-precondition", "The restaurant does not deliver to this address.");
      }
      orderZoneId = matchingZone.id;
    }

    const productRefs = items.map((item) => {
      if (typeof item.productId !== "string") throw new HttpsError("invalid-argument", "Invalid product.");
      return db.collection("product").doc(item.productId);
    });
    const productDocs = await Promise.all(productRefs.map((ref) => transaction.get(ref)));

    let subtotalMinor = 0;
    let productTaxMinor = 0;
    const snapshots: Array<Record<string, unknown>> = [];
    for (let index = 0; index < items.length; index++) {
      const item = items[index];
      const product = productDocs[index];
      if (!product.exists || product.get("vendorId") !== vendorId || product.get("inStock") !== true) {
        throw new HttpsError("failed-precondition", "An item is unavailable.");
      }
      const quantity = item.quantity;
      if (!Number.isSafeInteger(quantity) || (quantity as number) < 1 || (quantity as number) > 100) {
        throw new HttpsError("invalid-argument", "Invalid item quantity.");
      }
      const maxQuantity = Number(product.get("maxQuantity"));
      if (Number.isFinite(maxQuantity) && maxQuantity > 0 && (quantity as number) > maxQuantity) {
        throw new HttpsError("failed-precondition", "An item exceeds its available quantity.");
      }
      const baseMinor = moneyMinor(product.get("price"));
      const discount = Number(product.get("discount") ?? 0);
      const discountType = product.get("discountType");
      let discountedBaseMinor = baseMinor;
      if (Number.isFinite(discount) && discount > 0) {
        if (discountType === "Fixed") discountedBaseMinor = Math.max(0, baseMinor - moneyMinor(discount));
        else {
          if (discount > 100) throw new HttpsError("failed-precondition", "Product discount is invalid.");
          discountedBaseMinor = Math.max(0, Math.round(baseMinor * (100 - discount) / 100));
        }
      } else if (Number.isFinite(discount) && discount < 0) {
        throw new HttpsError("failed-precondition", "Product discount is invalid.");
      }
      let itemMinor = discountedBaseMinor;
      let variationSnapshot: Record<string, unknown> | null = null;

      const variation = item.variation as Record<string, unknown> | undefined;
      if (variation) {
        if (typeof variation.name !== "string") {
          throw new HttpsError("invalid-argument", "Invalid product variation.");
        }
        const group = safeList(product.get("variationList")).find((entry) => entry.name === variation.name);
        const selectedOptions = safeList(variation.optionList);
        if (!group || group.inStock === false || selectedOptions.length !== 1) {
          throw new HttpsError("invalid-argument", "Invalid product variation selection.");
        }
        const selectedName = selectedOptions[0].name;
        const selectedOption = safeList(group.optionList).find((option) => option.name === selectedName);
        if (!selectedOption || selectedOption.inStock === false) {
          throw new HttpsError("failed-precondition", "A selected product variation is unavailable.");
        }
        itemMinor = moneyMinor(selectedOption.price);
        variationSnapshot = {
          name: variation.name,
          optionList: [{name: selectedOption.name, price: formatMinorAmount(itemMinor)}],
          inStock: true,
        };
      }
      const selectedAddons = safeList(item.addOns);
      const selectedAddonNames = selectedAddons.map((addon) => addon.name);
      if (selectedAddonNames.some((name) => typeof name !== "string") ||
        new Set(selectedAddonNames).size !== selectedAddonNames.length) {
        throw new HttpsError("invalid-argument", "Invalid product add-ons.");
      }
      const availableAddons = safeList(product.get("addonsList"));
      const addonSnapshots: Array<Record<string, unknown>> = [];
      for (const addonName of selectedAddonNames) {
        const addon = availableAddons.find((entry) => entry.name === addonName);
        if (!addon || addon.inStock === false) {
          throw new HttpsError("failed-precondition", "A selected product add-on is unavailable.");
        }
        const addonMinor = moneyMinor(addon.price);
        itemMinor += addonMinor;
        addonSnapshots.push({
          name: addon.name,
          price: formatMinorAmount(addonMinor),
          inStock: true,
        });
      }
      const totalMinor = itemMinor * (quantity as number);
      subtotalMinor += totalMinor;
      if (!Number.isSafeInteger(subtotalMinor)) {
        throw new HttpsError("failed-precondition", "Order subtotal is outside the supported range.");
      }
      const productTaxes = safeList(product.get("taxes"));
      for (const tax of productTaxes) {
        if (tax.active === false) continue;
        const taxValue = moneyMinor(tax.value);
        productTaxMinor += (tax.isFix === true ? taxValue : Math.round(totalMinor * taxValue / 10_000));
      }
      snapshots.push({
        productId: product.id,
        productName: product.get("productName") ?? "",
        quantity,
        itemPrice: formatMinorAmount(itemMinor),
        totalAmount: formatMinorAmount(totalMinor),
        vendorId,
        taxes: productTaxes,
        variation: variationSnapshot,
        addOns: addonSnapshots,
      });
    }

    const platformSetting = await transaction.get(db.collection("settings").doc("platform_fee_settings"));
    let platformMinor = 0;
    if (platformSetting.get("platformFeeActive") === true) platformMinor = moneyMinor(platformSetting.get("platformFee"));

    let deliveryMinor = 0;
    let packagingMinor = 0;
    let deliveryTaxMinor = 0;
    let packagingTaxMinor = 0;
    let restaurantTaxMinor = 0;
    const taxList: Array<Record<string, unknown>> = [];
    const packagingTaxList: Array<Record<string, unknown>> = [];
    const deliveryTaxList: Array<Record<string, unknown>> = [];
    const taxSettings = await transaction.get(db.collection("settings").doc("globalValue"));
    const taxMode = taxSettings.get("taxMode") === "product_wise" ? "product_wise" : "order_wise";
    const activeTaxes = await transaction.get(
      db.collection("country_tax").where("active", "==", true),
    );
    const taxCountries = [...new Set(activeTaxes.docs
      .map((tax) => tax.get("country"))
      .filter((country): country is string => typeof country === "string"))];
    const taxCountry = vendor.get("country") ?? taxSettings.get("taxCountry") ??
      (taxCountries.length === 1 ? taxCountries[0] : undefined);
    if (!taxCountry && activeTaxes.docs.length > 0) {
      throw new HttpsError("failed-precondition", "Restaurant tax region is not configured.");
    }
    const taxesForCountry = activeTaxes.docs.filter((tax) => tax.get("country") === taxCountry);
    if (deliveryType === "home_delivery") {
      const deliveryEnabledSetting = await transaction.get(db.collection("settings").doc("constant"));
      const selfDelivery = deliveryEnabledSetting.get("isSelfDelivery") === true &&
        vendor.get("isSelfDelivery") === true;
      if (deliveryEnabledSetting.get("isDeliveryCharge") === true && !selfDelivery) {
        const charge = taxSettings.get("deliveryCharge") as Record<string, unknown> | undefined;
        if (!charge) throw new HttpsError("failed-precondition", "Delivery pricing is not configured.");
        const vendorLocation = vendor.get("address")?.location;
        const customerLocation = customerAddress?.location;
        const meters = haversineMinor(vendorLocation, customerLocation);
        const kilometers = meters / 1000;
        const minimumKm = Number(charge.minimumChargeWithinKm);
        if (!Number.isFinite(minimumKm) || minimumKm < 0) {
          throw new HttpsError("failed-precondition", "Delivery pricing is invalid.");
        }
        const perKmMinor = kilometers <= minimumKm
          ? moneyMinor(charge.fareMinimumCharge)
          : moneyMinor(charge.farPerKm);
        deliveryMinor = Math.round(perKmMinor * kilometers);
      }
    }

    const packaging = vendor.get("packagingFee") as Record<string, unknown> | undefined;
    if (platformSetting.get("packagingFeeActive") === true && packaging?.active === true) {
      packagingMinor = moneyMinor(packaging.price);
    }

    let discountMinor = 0;
    let couponSnapshot: Record<string, unknown> | null = null;
    if (couponCode) {
      const coupons = await transaction.get(db.collection("coupon").where("code", "==", couponCode).limit(2));
      if (coupons.size > 1) {
        throw new HttpsError("failed-precondition", "Coupon configuration is ambiguous.");
      }
      if (!coupons.empty) {
        const coupon = coupons.docs[0];
        if (coupon.get("active") === true && coupon.get("vendorId") === vendorId) {
          const expiresAt = coupon.get("expireAt");
          if (expiresAt != null && typeof expiresAt.toDate !== "function") {
            throw new HttpsError("failed-precondition", "Coupon expiry is invalid.");
          }
          const eligibleCustomerIds = coupon.get("customerIds");
          const privateEligible = coupon.get("isPrivate") !== true ||
            coupon.get("customerId") === customerId ||
            (Array.isArray(eligibleCustomerIds) && eligibleCustomerIds.includes(customerId));
          if (!privateEligible || (expiresAt && typeof expiresAt.toDate === "function" &&
            expiresAt.toDate().getTime() <= Date.now())) {
            throw new HttpsError("failed-precondition", "Coupon is not available for this order.");
          }
          const minimumMinor = moneyMinor(coupon.get("minAmount"));
          if (subtotalMinor >= minimumMinor) {
            if (coupon.get("isFix") === true) {
              discountMinor = Math.min(subtotalMinor, moneyMinor(coupon.get("amount")));
            } else {
              const percentage = Number(coupon.get("amount"));
              if (!Number.isFinite(percentage) || percentage < 0 || percentage > 100) {
                throw new HttpsError("failed-precondition", "Coupon discount is invalid.");
              }
              discountMinor = Math.round(subtotalMinor * percentage / 100);
            }
          } else {
            throw new HttpsError("failed-precondition", "Coupon is not available for this restaurant.");
          }
          couponSnapshot = {
            id: coupon.id,
            title: coupon.get("title") ?? "",
            code: coupon.get("code"),
            vendorId,
            active: true,
            amount: coupon.get("amount"),
            minAmount: coupon.get("minAmount"),
            expireAt: expiresAt ?? null,
            isFix: coupon.get("isFix") === true,
            isPrivate: coupon.get("isPrivate") === true,
            isVendorOffer: coupon.get("isVendorOffer") === true,
          };
        } else {
          throw new HttpsError("not-found", "Coupon was not found.");
        }
      } else {
        throw new HttpsError("not-found", "Coupon was not found.");
      }
    }

    if (taxMode === "product_wise") {
      restaurantTaxMinor = productTaxMinor;
    } else {
      const restaurantTaxes = taxesForCountry.filter((tax) => tax.get("type") === "restaurant");
      if (!taxCountry && activeTaxes.docs.some((tax) => tax.get("type") === "restaurant")) {
        throw new HttpsError("failed-precondition", "Restaurant tax region is not configured.");
      }
      for (const tax of restaurantTaxes) {
        const value = moneyMinor(tax.get("value"));
        restaurantTaxMinor += tax.get("isFix") === true
          ? value
          : Math.round(Math.max(0, subtotalMinor - discountMinor) * value / 10_000);
      }
    }
    for (const tax of taxesForCountry) {
      const type = tax.get("type");
      if (type !== "delivery" && type !== "packaging") continue;
      const value = moneyMinor(tax.get("value"));
      if (type === "delivery") {
        deliveryTaxMinor += tax.get("isFix") === true ? value : Math.round(deliveryMinor * value / 10_000);
        deliveryTaxList.push(tax.data());
      } else {
        packagingTaxMinor += tax.get("isFix") === true ? value : Math.round(packagingMinor * value / 10_000);
        packagingTaxList.push(tax.data());
      }
    }
    if (restaurantTaxMinor > 0) {
      taxList.push({name: "Restaurant Tax", isFix: true, value: formatMinorAmount(restaurantTaxMinor)});
    }

    const totalMinor = Math.max(0, subtotalMinor - discountMinor + restaurantTaxMinor +
      packagingMinor + packagingTaxMinor + platformMinor + deliveryMinor + deliveryTaxMinor + tipMinor);
    if (!Number.isSafeInteger(totalMinor)) {
      throw new HttpsError("failed-precondition", "Order total is outside the supported range.");
    }
    const orderId = createHash("sha256").update(operationId).digest("hex").slice(0, 24);
    const orderRef = db.collection("orders").doc(orderId);
    const deliverySecretRef = db.collection("order_delivery_secrets").doc(orderId);
    const deliveryOtp = deliveryType === "home_delivery" ? randomInt(1000, 10000).toString() : null;
    const lifecycle = initialOrderLifecycle(paymentType);

    if (paymentType === "wallet") {
      const balance = parseBalanceMinor(customer.data()?.walletAmount ?? "0");
      if (balance < totalMinor) throw new HttpsError("failed-precondition", "Insufficient wallet balance.");
      transaction.update(customerRef, {walletAmount: formatMinorAmount(balance - totalMinor)});
      const walletLedgerRef = db.collection("wallet_transaction").doc(`${operationId}_order`);
      transaction.create(walletLedgerRef, {
        id: `${operationId}_order`,
        transactionId: operationId,
        orderId,
        userId: customerId,
        amount: formatMinorAmount(totalMinor),
        amountMinor: totalMinor,
        isCredit: false,
        type: "user",
        paymentType: "wallet",
        note: "Order payment",
        createdDate: FieldValue.serverTimestamp(),
        balanceAfterMinor: balance - totalMinor,
      });
    }

    transaction.create(operationRef, {
      id: operationId,
      kind: "order",
      customerId,
      orderId,
      paymentType,
      amountMinor: totalMinor,
      requestFingerprint,
      createdAt: FieldValue.serverTimestamp(),
    });
    const notificationRef = db.collection("notification").doc(
      createHash("sha256").update(`${operationId}:${customerId}`).digest("hex"),
    );
    transaction.create(notificationRef, {
      id: notificationRef.id,
      type: "order",
      userType: "user",
      customerId,
      title: "Order placed",
      description: "Your Koolbox order was placed successfully.",
      isRead: false,
      transactionId: orderId,
      createdAt: FieldValue.serverTimestamp(),
    });
    transaction.set(orderRef, {
      id: orderId,
      customerId,
      vendorId,
      cartItems: snapshots,
      ...lifecycle,
      adminStatus: "order_pending",
      orderStatus: "pending",
      customerStatus: "pending",
      paymentType,
      paymentStatus: lifecycle.paymentStatus,
      paymentState: lifecycle.paymentState,
      transactionPaymentId: paymentType === "wallet" ? operationId : "",
      subTotal: formatMinorAmount(subtotalMinor),
      totalAmount: formatMinorAmount(totalMinor),
      discount: formatMinorAmount(discountMinor),
      deliveryCharge: formatMinorAmount(deliveryMinor),
      platFormFee: formatMinorAmount(platformMinor),
      packagingFee: formatMinorAmount(packagingMinor),
      taxList,
      packagingTaxList,
      deliveryTaxList,
      taxMode,
      restaurantTaxAmount: formatMinorAmount(restaurantTaxMinor),
      packagingTaxAmount: formatMinorAmount(packagingTaxMinor),
      deliveryTaxAmount: formatMinorAmount(deliveryTaxMinor),
      deliveryTip: formatMinorAmount(tipMinor),
      deliveryType,
      customerAddress,
      deliveryInstruction,
      cookingInstruction,
      zoneId: orderZoneId,
      coupon: couponSnapshot,
      createdAt: FieldValue.serverTimestamp(),
      orderOperationId: operationId,
    });
    if (deliveryOtp !== null) {
      transaction.create(deliverySecretRef, {
        id: orderId,
        orderId,
        customerId,
        otp: deliveryOtp,
        createdAt: FieldValue.serverTimestamp(),
      });
    }
    transaction.create(orderRef.collection("events").doc("created"), {
      id: "created",
      actorId: customerId,
      actorRole: "customer",
      action: "order_created",
      reason: "Customer placed order",
      createdAt: FieldValue.serverTimestamp(),
    });
    return {
      duplicate: false,
      orderId,
      amountMinor: totalMinor,
      paymentState: paymentType === "wallet" ? "paid" : "unpaid",
    };
  });

  if (!result.duplicate) {
    await sendOrderNotification(customerId, "Order placed", "Your Koolbox order was placed successfully.", result.orderId);
  }
  return {
    ...result,
    totalAmount: formatMinorAmount(result.amountMinor),
  };
});

export const transitionOrder = onCall({enforceAppCheck: true}, async (request) => {
  try {
    return await performOrderAction(request as {
      auth: {uid: string; token: Record<string, unknown>} | null;
      data: Record<string, unknown>;
    });
  } catch (error) {
    lifecycleHttpsError(error);
  }
});

export const getOrderDeliveryOtp = onCall({enforceAppCheck: true}, async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to view the delivery code.");
  const orderId = request.data?.orderId;
  if (typeof orderId !== "string" || orderId.length < 1 || orderId.length > 128) {
    throw new HttpsError("invalid-argument", "A valid order ID is required.");
  }

  const orderRef = db.collection("orders").doc(orderId);
  const secretRef = db.collection("order_delivery_secrets").doc(orderId);
  return db.runTransaction(async (transaction) => {
    const order = await transaction.get(orderRef);
    if (!order.exists || order.get("customerId") !== request.auth!.uid) {
      throw new HttpsError("permission-denied", "Only the order customer can view the delivery code.");
    }
    const secret = await transaction.get(secretRef);
    const status = String(order.get("orderStatus"));
    const internalStatus = String(order.get("internalStatus") ?? "");
    const driverLegStarted = ["driver_assigned", "driver_confirmed", "picked_up"].includes(internalStatus) ||
      ["driver_assigned", "driver_accepted", "driver_picked"].includes(status);
    if (order.get("deliveryType") === "take_away" || !driverLegStarted ||
      order.get("driverDeliveryReported") === true ||
      ["completed", "cancelled"].includes(status)) {
      throw new HttpsError("failed-precondition", "The delivery code is not available at this order stage.");
    }

    const legacyOtp = order.get("otp");
    const otp = secret.exists ? secret.get("otp") : legacyOtp;
    if (typeof otp !== "string" || !/^\d{4}$/.test(otp)) {
      throw new HttpsError("not-found", "The delivery code is unavailable.");
    }
    if (typeof legacyOtp === "string") {
      if (!secret.exists) {
        transaction.create(secretRef, {
          orderId,
          customerId: request.auth!.uid,
          otp: legacyOtp,
          createdAt: FieldValue.serverTimestamp(),
        });
      }
      transaction.update(orderRef, {otp: FieldValue.delete()});
    }
    return {orderId, otp};
  });
});

export const confirmCashCollected = onCall({enforceAppCheck: true}, async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to continue.");
  if (!isOperator(request.auth.token)) {
    throw new HttpsError("permission-denied", "Authorized operator permission is required.");
  }
  const {orderId, idempotencyKey, reason} = request.data ?? {};
  return performOrderAction({
    auth: {uid: request.auth.uid, token: request.auth.token},
    data: {
      orderId,
      action: "operator_confirm_cash",
      idempotencyKey,
      reason,
    },
  });
});
