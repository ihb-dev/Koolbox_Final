export type CustomerOrderStatus =
  | "pending"
  | "preparing"
  | "on_the_way"
  | "completed"
  | "cancelled";
export type CustomerPaymentStatus = "unpaid" | "paid";
export type OrderActorRole = "customer" | "restaurant" | "driver" | "operator";
export type OrderAction =
  | "restaurant_accept"
  | "restaurant_reject"
  | "restaurant_ready"
  | "restaurant_complete_takeaway"
  | "assign_driver"
  | "driver_accept"
  | "driver_reject"
  | "driver_pickup"
  | "driver_report_delivery"
  | "driver_report_failed"
  | "driver_report_cash"
  | "customer_confirm_receipt"
  | "customer_cancel"
  | "operator_dispute_cash"
  | "operator_confirm_cash"
  | "operator_resolve_dispute";

export interface OrderActor {
  uid: string;
  role: OrderActorRole;
}

export interface LifecycleResult {
  patch: Record<string, unknown>;
  refundWallet: boolean;
}

export class OrderLifecycleError extends Error {
  constructor(readonly code: string) {
    super(code);
  }
}

export function assertActionIdempotencyReplay(
  existing: Record<string, unknown>,
  input: {actorId: string; orderId: string; fingerprint: string},
): void {
  if (existing.actorId !== input.actorId ||
    existing.orderId !== input.orderId ||
    existing.fingerprint !== input.fingerprint) {
    throw new OrderLifecycleError("already-exists");
  }
}

function assert(condition: boolean, code: string): asserts condition {
  if (!condition) throw new OrderLifecycleError(code);
}

function isPaid(order: Record<string, unknown>): boolean {
  return order.paymentStatus === "paid" || order.paymentStatus === true;
}

export function initialOrderLifecycle(paymentType: "wallet" | "cash_on_delivery") {
  const paymentStatus: CustomerPaymentStatus =
    paymentType === "wallet" ? "paid" : "unpaid";
  return {
    orderStatus: "pending" satisfies CustomerOrderStatus,
    customerStatus: "pending" satisfies CustomerOrderStatus,
    internalStatus: "awaiting_restaurant",
    paymentStatus,
    paymentState: paymentStatus,
    paymentCollected: paymentType === "wallet",
    cashCollectionStatus: paymentType === "wallet" ? "not_applicable" : "not_reported",
    customerReceiptConfirmed: false,
    driverDeliveryReported: false,
  };
}

export function applyOrderAction(
  order: Record<string, unknown>,
  action: OrderAction,
  actor: OrderActor,
  input: {
    now: Date;
    reason: string;
    driverId?: string;
    failureReason?: "failed_delivery" | "customer_unavailable" | "customer_refused";
    resolution?: "confirm_delivery" | "confirm_cash" | "mark_not_delivered";
  },
): LifecycleResult {
  const patch: Record<string, unknown> = {
    updatedAt: input.now,
    lastAction: action,
  };
  let refundWallet = false;
  const status = order.orderStatus;
  const internal = order.internalStatus;

  switch (action) {
  case "restaurant_accept":
    assert(actor.role === "restaurant", "permission-denied");
    assert(status === "pending" && internal === "awaiting_restaurant", "failed-precondition");
    patch.orderStatus = "preparing";
    patch.customerStatus = "preparing";
    patch.internalStatus = "preparing";
    break;
  case "restaurant_reject":
    assert(actor.role === "restaurant", "permission-denied");
    assert(status === "pending" && internal === "awaiting_restaurant", "failed-precondition");
    patch.orderStatus = "cancelled";
    patch.customerStatus = "cancelled";
    patch.internalStatus = "restaurant_rejected";
    patch.cancelledAt = input.now;
    patch.cancelledBy = actor.uid;
    patch.cancelledReason = input.reason;
    refundWallet = order.paymentType === "wallet" && isPaid(order);
    if (refundWallet) patch.refundStatus = "refunded";
    break;
  case "restaurant_ready":
    assert(actor.role === "restaurant", "permission-denied");
    assert(status === "preparing" &&
      (internal === "preparing" || internal === "driver_assigned" ||
        internal === "driver_confirmed"), "failed-precondition");
    // Additive flag: records that the food is prepared without disturbing the
    // assignment/lifecycle internal state.
    patch.foodReady = true;
    patch.foodReadyAt = input.now;
    break;
  case "restaurant_complete_takeaway":
    assert(actor.role === "restaurant", "permission-denied");
    assert(order.deliveryType === "take_away" || order.deliveryType === "takeaway",
      "failed-precondition");
    assert(status === "preparing" && order.foodReady === true, "failed-precondition");
    if (isPaid(order)) {
      patch.orderStatus = "completed";
      patch.customerStatus = "completed";
      patch.internalStatus = "completed";
      patch.completedAt = input.now;
    } else {
      // Cash at the counter: the restaurant reports collection and an
      // operator confirms it afterwards (audited cash path).
      patch.cashCollectionStatus = "reported";
      patch.cashCollectionReportedBy = actor.uid;
      patch.cashCollectionReportedAt = input.now;
      patch.internalStatus = "awaiting_cash_confirmation";
    }
    break;
  case "assign_driver":
    // Operators may assign any verified online driver; restaurant owners may
    // assign their own (self-delivery) drivers. The server verifies both the
    // actor's identity and the driver document (see orders/index.ts).
    assert(actor.role === "operator" || actor.role === "restaurant", "permission-denied");
    assert(status === "preparing" &&
      (internal === "preparing" || internal === "driver_assign_rejected"), "failed-precondition");
    assert(typeof input.driverId === "string" && input.driverId.length > 0, "invalid-argument");
    patch.driverId = input.driverId;
    patch.internalStatus = "driver_assigned";
    patch.driverAssignedAt = input.now;
    break;
  case "driver_accept":
    assert(actor.role === "driver" && order.driverId === actor.uid, "permission-denied");
    assert(status === "preparing" && internal === "driver_assigned", "failed-precondition");
    patch.internalStatus = "driver_confirmed";
    patch.driverAcceptedAt = input.now;
    break;
  case "driver_reject":
    assert(actor.role === "driver" && order.driverId === actor.uid, "permission-denied");
    assert(status === "preparing" &&
      (internal === "driver_assigned" || internal === "driver_confirmed"), "failed-precondition");
    patch.driverId = "";
    patch.internalStatus = "driver_assign_rejected";
    patch.driverRejectedAt = input.now;
    const rejectedDrivers = Array.isArray(order.rejectedDriverIds)
      ? [...order.rejectedDriverIds as unknown[]]
      : [];
    rejectedDrivers.push({driverId: actor.uid, reason: input.reason});
    patch.rejectedDriverIds = rejectedDrivers;
    break;
  case "driver_pickup":
    assert(actor.role === "driver" && order.driverId === actor.uid, "permission-denied");
    assert(status === "preparing" &&
      (internal === "driver_assigned" || internal === "driver_confirmed"), "failed-precondition");
    patch.orderStatus = "on_the_way";
    patch.customerStatus = "on_the_way";
    patch.internalStatus = "picked_up";
    patch.pickedUpAt = input.now;
    break;
  case "driver_report_delivery":
    assert(actor.role === "driver" && order.driverId === actor.uid, "permission-denied");
    assert(status === "on_the_way" && internal === "picked_up", "failed-precondition");
    patch.internalStatus = "delivery_reported";
    patch.driverDeliveryReported = true;
    patch.driverDeliveryReportedAt = input.now;
    break;
  case "driver_report_failed":
    assert(actor.role === "driver" && order.driverId === actor.uid, "permission-denied");
    assert(status === "on_the_way" && internal === "picked_up", "failed-precondition");
    assert(input.failureReason !== undefined, "invalid-argument");
    patch.internalStatus = "delivery_disputed";
    patch.deliveryFailureReason = input.failureReason;
    patch.deliveryFailureReportedAt = input.now;
    break;
  case "driver_report_cash":
    assert(actor.role === "driver" && order.driverId === actor.uid, "permission-denied");
    assert(order.paymentType === "cash_on_delivery", "failed-precondition");
    assert(internal === "delivery_reported" || internal === "awaiting_cash_confirmation", "failed-precondition");
    assert(order.paymentStatus === "unpaid", "failed-precondition");
    patch.cashCollectionStatus = "reported";
    patch.cashCollectionReportedBy = actor.uid;
    patch.cashCollectionReportedAt = input.now;
    patch.internalStatus = "cash_reported";
    break;
  case "customer_confirm_receipt":
    assert(actor.role === "customer" && order.customerId === actor.uid, "permission-denied");
    assert(order.driverDeliveryReported === true, "failed-precondition");
    assert(order.customerReceiptConfirmed !== true, "already-exists");
    patch.customerReceiptConfirmed = true;
    patch.customerReceiptConfirmedAt = input.now;
    if (isPaid(order)) {
      patch.orderStatus = "completed";
      patch.customerStatus = "completed";
      patch.internalStatus = "completed";
      patch.completedAt = input.now;
    } else {
      patch.internalStatus = "awaiting_cash_confirmation";
    }
    break;
  case "customer_cancel":
    assert(actor.role === "customer" && order.customerId === actor.uid, "permission-denied");
    assert((status === "pending" && internal === "awaiting_restaurant") ||
      (status === "order_pending" && internal === undefined), "failed-precondition");
    patch.orderStatus = "cancelled";
    patch.customerStatus = "cancelled";
    patch.internalStatus = "customer_cancelled";
    patch.cancelledAt = input.now;
    patch.cancelledBy = actor.uid;
    patch.cancelledReason = input.reason;
    refundWallet = order.paymentType === "wallet" && isPaid(order);
    if (refundWallet) patch.refundStatus = "refunded";
    break;
  case "operator_dispute_cash":
    assert(actor.role === "operator", "permission-denied");
    assert(order.paymentType === "cash_on_delivery" && order.cashCollectionStatus === "reported", "failed-precondition");
    patch.cashCollectionStatus = "disputed";
    patch.cashDisputedBy = actor.uid;
    patch.cashDisputedAt = input.now;
    patch.cashDisputeReason = input.reason;
    patch.internalStatus = "cash_disputed";
    break;
  case "operator_confirm_cash":
    assert(actor.role === "operator", "permission-denied");
    assert(order.paymentType === "cash_on_delivery", "failed-precondition");
    assert(order.paymentStatus === "unpaid" && order.cashCollectionStatus === "reported", "failed-precondition");
    patch.paymentStatus = "paid";
    patch.paymentState = "paid";
    patch.paymentCollected = true;
    patch.cashCollectionStatus = "confirmed";
    patch.cashCollectedAt = input.now;
    patch.cashCollectedBy = actor.uid;
    if (order.customerReceiptConfirmed === true && order.driverDeliveryReported === true) {
      patch.orderStatus = "completed";
      patch.customerStatus = "completed";
      patch.internalStatus = "completed";
      patch.completedAt = input.now;
    } else if (order.deliveryType === "take_away" || order.deliveryType === "takeaway") {
      // Takeaway orders have no driver leg: once the operator confirms the
      // counter cash collection the order is complete.
      patch.orderStatus = "completed";
      patch.customerStatus = "completed";
      patch.internalStatus = "completed";
      patch.completedAt = input.now;
    } else if (order.customerReceiptConfirmed === true) {
      patch.internalStatus = "awaiting_delivery_confirmation";
    } else {
      patch.internalStatus = "cash_confirmed";
    }
    break;
  case "operator_resolve_dispute":
    assert(actor.role === "operator", "permission-denied");
    assert(internal === "delivery_disputed" || order.cashCollectionStatus === "disputed", "failed-precondition");
    assert(input.resolution !== undefined, "invalid-argument");
    if (input.resolution === "confirm_delivery") {
      assert(internal === "delivery_disputed", "failed-precondition");
      patch.driverDeliveryReported = true;
      patch.deliveryVerified = true;
      patch.deliveryVerifiedBy = actor.uid;
      patch.deliveryVerifiedAt = input.now;
      if (isPaid(order)) {
        patch.orderStatus = "completed";
        patch.customerStatus = "completed";
        patch.internalStatus = "completed";
        patch.customerReceiptConfirmed = true;
        patch.completedAt = input.now;
      } else {
        patch.orderStatus = "on_the_way";
        patch.customerStatus = "on_the_way";
        patch.internalStatus = "awaiting_cash_confirmation";
      }
    } else if (input.resolution === "confirm_cash") {
      assert(order.paymentType === "cash_on_delivery" &&
        (order.cashCollectionStatus === "reported" || order.cashCollectionStatus === "disputed"), "failed-precondition");
      patch.paymentStatus = "paid";
      patch.paymentState = "paid";
      patch.paymentCollected = true;
      patch.cashCollectionStatus = "confirmed";
      patch.cashCollectedAt = input.now;
      patch.cashCollectedBy = actor.uid;
      patch.cashDisputeResolvedBy = actor.uid;
      patch.cashDisputeResolvedAt = input.now;
      if (order.customerReceiptConfirmed === true && order.driverDeliveryReported === true) {
        patch.orderStatus = "completed";
        patch.customerStatus = "completed";
        patch.internalStatus = "completed";
        patch.completedAt = input.now;
      } else {
        patch.internalStatus = "cash_confirmed";
      }
    } else {
      assert(internal === "delivery_disputed", "failed-precondition");
      patch.orderStatus = "cancelled";
      patch.customerStatus = "cancelled";
      patch.internalStatus = "cancelled_after_dispute";
      patch.cancelledAt = input.now;
      patch.cancelledBy = actor.uid;
      patch.cancelledReason = input.reason;
      refundWallet = order.paymentType === "wallet" && isPaid(order) && order.refundStatus !== "refunded";
      if (refundWallet) patch.refundStatus = "refunded";
      if (order.paymentType === "cash_on_delivery" && isPaid(order)) {
        patch.refundStatus = "manual_refund_required";
      }
    }
    patch.disputeResolution = input.resolution;
    patch.disputeResolvedBy = actor.uid;
    patch.disputeResolvedAt = input.now;
    break;
  }

  return {patch, refundWallet};
}
