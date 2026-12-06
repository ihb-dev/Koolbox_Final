import * as assert from "node:assert/strict";
import {test} from "node:test";

import {
  applyOrderAction,
  assertActionIdempotencyReplay,
  initialOrderLifecycle,
  legacyAdminOrderStatus,
  OrderLifecycleError,
  updateDriverActiveOrderIds,
  type OrderActor,
} from "./lifecycle";

const now = new Date("2026-11-24T12:00:00.000Z");
const customer: OrderActor = {uid: "customer-1", role: "customer"};
const restaurant: OrderActor = {uid: "restaurant-1", role: "restaurant"};
const driver: OrderActor = {uid: "driver-1", role: "driver"};
const operator: OrderActor = {uid: "operator-1", role: "operator"};

function order(paymentType: "wallet" | "cash_on_delivery" = "cash_on_delivery") {
  return {
    customerId: customer.uid,
    paymentType,
    ...initialOrderLifecycle(paymentType),
  } as Record<string, unknown>;
}

function action(
  current: Record<string, unknown>,
  name: Parameters<typeof applyOrderAction>[1],
  actor: OrderActor,
  input: Partial<Parameters<typeof applyOrderAction>[3]> = {},
) {
  return applyOrderAction(current, name, actor, {
    now,
    reason: "Test reason",
    ...input,
  });
}

function assertCode(code: string, callback: () => unknown) {
  assert.throws(callback, (error: unknown) =>
    error instanceof OrderLifecycleError && error.code === code);
}

test("Admin status projection keeps canonical lifecycle writes filterable", () => {
  assert.equal(legacyAdminOrderStatus({orderStatus: "pending"}), "order_pending");
  assert.equal(legacyAdminOrderStatus({orderStatus: "preparing", internalStatus: "preparing"}), "order_accepted");
  assert.equal(legacyAdminOrderStatus({orderStatus: "preparing", internalStatus: "driver_assigned"}), "driver_assigned");
  assert.equal(legacyAdminOrderStatus({orderStatus: "preparing", internalStatus: "driver_confirmed"}), "driver_accepted");
  assert.equal(legacyAdminOrderStatus({orderStatus: "preparing", internalStatus: "driver_assign_rejected"}), "driver_rejected");
  assert.equal(legacyAdminOrderStatus({orderStatus: "preparing", internalStatus: "driver_assigned", foodReady: true}), "order_on_ready");
  assert.equal(legacyAdminOrderStatus({orderStatus: "on_the_way", internalStatus: "picked_up"}), "driver_picked");
  assert.equal(legacyAdminOrderStatus({orderStatus: "completed"}), "order_complete");
  assert.equal(legacyAdminOrderStatus({orderStatus: "cancelled", internalStatus: "restaurant_rejected"}), "order_rejected");
  assert.equal(legacyAdminOrderStatus({orderStatus: "cancelled", internalStatus: "customer_cancelled"}), "order_cancel");
});

test("driver status follows the de-duplicated server-owned active order list", () => {
  assert.deepEqual(updateDriverActiveOrderIds(
    ["order-1", "order-2", "order-2", null, 7],
    "order-3",
    "assign",
  ), {
    activeOrderIds: ["order-1", "order-2", "order-3"],
    status: "busy",
  });
  assert.deepEqual(updateDriverActiveOrderIds(["order-1", "order-2"], "order-1", "remove"), {
    activeOrderIds: ["order-2"],
    status: "busy",
  });
  assert.deepEqual(updateDriverActiveOrderIds(["order-1"], "order-1", "remove"), {
    activeOrderIds: [],
    status: "free",
  });
});

test("COD creation begins pending and unpaid", () => {
  assert.deepEqual(initialOrderLifecycle("cash_on_delivery"), {
    orderStatus: "pending",
    customerStatus: "pending",
    internalStatus: "awaiting_restaurant",
    paymentStatus: "unpaid",
    paymentState: "unpaid",
    paymentCollected: false,
    cashCollectionStatus: "not_reported",
    customerReceiptConfirmed: false,
    driverDeliveryReported: false,
  });
});

test("wallet creation begins paid while delivery remains pending", () => {
  const state = initialOrderLifecycle("wallet");
  assert.equal(state.orderStatus, "pending");
  assert.equal(state.paymentStatus, "paid");
  assert.equal(state.paymentCollected, true);
});

test("restaurant accepts into preparing and rejects into cancelled", () => {
  const accepted = action(order(), "restaurant_accept", restaurant).patch;
  assert.equal(accepted.customerStatus, "preparing");
  const rejected = action(order("wallet"), "restaurant_reject", restaurant).patch;
  assert.equal(rejected.customerStatus, "cancelled");
  assert.equal(action(order("wallet"), "restaurant_reject", restaurant).refundWallet, true);
});

test("restaurant can cancel an accepted order only before a driver is assigned", () => {
  const preparing = {
    ...order("wallet"),
    orderStatus: "preparing",
    internalStatus: "preparing",
  };
  const cancelled = action(preparing, "restaurant_cancel", restaurant, {
    reason: "No available delivery driver",
  });
  assert.equal(cancelled.patch.orderStatus, "cancelled");
  assert.equal(cancelled.patch.customerStatus, "cancelled");
  assert.equal(cancelled.patch.internalStatus, "restaurant_cancelled");
  assert.equal(cancelled.patch.refundStatus, "refunded");
  assert.equal(cancelled.refundWallet, true);

  const assigned = {...preparing, internalStatus: "driver_assigned", driverId: driver.uid};
  assertCode("failed-precondition", () => action(assigned, "restaurant_cancel", restaurant, {
    reason: "No available delivery driver",
  }));
  assertCode("failed-precondition", () => action({
    ...preparing,
    orderStatus: "on_the_way",
    internalStatus: "picked_up",
  }, "restaurant_cancel", restaurant, {reason: "No available delivery driver"}));
});

test("restaurant cannot act on another stage", () => {
  const current = {...order(), orderStatus: "preparing", internalStatus: "preparing"};
  assertCode("failed-precondition", () => action(current, "restaurant_accept", restaurant));
});

test("replaying a completed state transition with a new request is rejected", () => {
  const accepted = action(order(), "restaurant_accept", restaurant).patch;
  assertCode("failed-precondition", () => action(
    {...order(), ...accepted},
    "restaurant_accept",
    restaurant,
  ));
});

test("duplicate action keys replay only for the same actor, order, and request", () => {
  const existing = {
    actorId: customer.uid,
    orderId: "order-1",
    fingerprint: "request-fingerprint",
  };
  assert.doesNotThrow(() => assertActionIdempotencyReplay(existing, {
    actorId: customer.uid,
    orderId: "order-1",
    fingerprint: "request-fingerprint",
  }));
  assertCode("already-exists", () => assertActionIdempotencyReplay(existing, {
    actorId: customer.uid,
    orderId: "order-1",
    fingerprint: "different-request",
  }));
  assertCode("already-exists", () => assertActionIdempotencyReplay(existing, {
    actorId: "another-user",
    orderId: "order-1",
    fingerprint: "request-fingerprint",
  }));
});

test("operator assigns a driver and the assigned driver records pickup", () => {
  const current = {...order(), orderStatus: "preparing", internalStatus: "preparing"};
  const assigned = action(current, "assign_driver", operator, {driverId: driver.uid}).patch;
  const pickedUp = action(
    {...current, ...assigned},
    "driver_pickup",
    driver,
  ).patch;
  assert.equal(assigned.driverId, driver.uid);
  assert.equal(pickedUp.customerStatus, "on_the_way");
  assert.equal(pickedUp.internalStatus, "picked_up");
});

test("unassigned driver cannot pick up an order", () => {
  const current = {...order(), orderStatus: "preparing", internalStatus: "driver_assigned", driverId: "other"};
  assertCode("permission-denied", () => action(current, "driver_pickup", driver));
});

test("driver delivery report is separate from customer confirmation", () => {
  const current = {
    ...order("wallet"),
    orderStatus: "on_the_way",
    internalStatus: "picked_up",
    driverId: driver.uid,
  };
  const reported = action(current, "driver_report_delivery", driver).patch;
  assert.equal(reported.driverDeliveryReported, true);
  assert.equal(reported.customerStatus, undefined);
  const complete = action({...current, ...reported}, "customer_confirm_receipt", customer).patch;
  assert.equal(complete.customerStatus, "completed");
});

test("COD payment cannot be confirmed until driver cash is reported", () => {
  const current = {...order(), internalStatus: "delivery_reported"};
  assertCode("failed-precondition", () => action(current, "operator_confirm_cash", operator));
});

test("COD delivery report records cash collection separately from operator confirmation", () => {
  const current = {
    ...order(),
    orderStatus: "on_the_way",
    internalStatus: "picked_up",
    driverId: driver.uid,
  };
  const delivery = action(current, "driver_report_delivery", driver).patch;
  assert.equal(delivery.driverDeliveryReported, true);
  assert.equal(delivery.cashCollectionStatus, "reported");
  assert.equal(delivery.paymentStatus, undefined);

  const confirmed = action({...current, ...delivery}, "operator_confirm_cash", operator).patch;
  assert.equal(confirmed.paymentStatus, "paid");
  assert.notEqual(confirmed.orderStatus, "completed");
  const receipt = action({...current, ...delivery, ...confirmed}, "customer_confirm_receipt", customer).patch;
  assert.equal(receipt.orderStatus, "completed");
});

test("driver cash report and operator confirmation remain separate", () => {
  const current = {
    ...order(),
    orderStatus: "on_the_way",
    internalStatus: "delivery_reported",
    driverDeliveryReported: true,
    driverId: driver.uid,
  };
  const receipt = action(current, "customer_confirm_receipt", customer).patch;
  const report = action({...current, ...receipt}, "driver_report_cash", driver).patch;
  assert.equal(report.paymentStatus, undefined);
  const paid = action({...current, ...receipt, ...report}, "operator_confirm_cash", operator).patch;
  assert.equal(paid.paymentStatus, "paid");
  const complete = paid;
  assert.equal(complete.customerStatus, "completed");
});

test("operator cash dispute resolution confirms collection before payment becomes paid", () => {
  const current = {
    ...order(),
    orderStatus: "on_the_way",
    internalStatus: "cash_reported",
    cashCollectionStatus: "reported",
    customerReceiptConfirmed: true,
    driverDeliveryReported: true,
  };
  const disputed = action(current, "operator_dispute_cash", operator, {
    reason: "Cash amount needs verification",
  }).patch;
  assert.equal(disputed.paymentStatus, undefined);
  const resolved = action({...current, ...disputed}, "operator_resolve_dispute", operator, {
    resolution: "confirm_cash",
    reason: "Cash verified against order total",
  }).patch;
  assert.equal(resolved.paymentStatus, "paid");
  assert.equal(resolved.customerStatus, "completed");
});

test("customer cannot confirm delivery before driver reports delivery", () => {
  assertCode("failed-precondition", () => action(order("wallet"), "customer_confirm_receipt", customer));
});

test("customer cancellation only applies before restaurant acceptance", () => {
  const cancelled = action(order("wallet"), "customer_cancel", customer);
  assert.equal(cancelled.patch.customerStatus, "cancelled");
  assert.equal(cancelled.refundWallet, true);
  const accepted = {...order(), orderStatus: "preparing", internalStatus: "preparing"};
  assertCode("failed-precondition", () => action(accepted, "customer_cancel", customer));
  assertCode("permission-denied", () => action(
    order(),
    "customer_cancel",
    {uid: "another-customer", role: "customer"},
  ));
});

test("delivery failures enter internal dispute without exposing a new public status", () => {
  const current = {
    ...order(),
    orderStatus: "on_the_way",
    internalStatus: "picked_up",
    driverId: driver.uid,
  };
  const failed = action(current, "driver_report_failed", driver, {
    failureReason: "customer_unavailable",
  }).patch;
  assert.equal(failed.internalStatus, "delivery_disputed");
  assert.equal(failed.deliveryFailureReason, "customer_unavailable");
  assert.equal(failed.customerStatus, undefined);
});

test("operator can resolve delivery disputes and refunds paid wallet orders atomically", () => {
  const current = {
    ...order("wallet"),
    orderStatus: "on_the_way",
    internalStatus: "delivery_disputed",
  };
  const resolved = action(current, "operator_resolve_dispute", operator, {
    resolution: "mark_not_delivered",
  });
  assert.equal(resolved.patch.customerStatus, "cancelled");
  assert.equal(resolved.refundWallet, true);
});

test("customer, restaurant, and driver cannot perform operator cash resolution", () => {
  const current = {
    ...order(),
    internalStatus: "cash_reported",
    cashCollectionStatus: "reported",
  };
  assertCode("permission-denied", () => action(current, "operator_confirm_cash", customer));
  assertCode("permission-denied", () => action(current, "operator_confirm_cash", restaurant));
  assertCode("permission-denied", () => action(current, "operator_confirm_cash", driver));
});

test("restaurant marks food ready with an additive flag, keeping assignment state intact", () => {
  const current = {
    ...order(),
    orderStatus: "preparing",
    internalStatus: "driver_assigned",
    driverId: driver.uid,
  };
  const ready = action(current, "restaurant_ready", restaurant).patch;
  assert.equal(ready.foodReady, true);
  assert.equal(ready.internalStatus, undefined);
  assertCode("permission-denied", () => action(current, "restaurant_ready", driver));
  assertCode("failed-precondition", () => action(order(), "restaurant_ready", restaurant));
});

test("driver accepts an assignment into a confirmed internal state", () => {
  const current = {
    ...order(),
    orderStatus: "preparing",
    internalStatus: "driver_assigned",
    driverId: driver.uid,
  };
  const confirmed = action(current, "driver_accept", driver).patch;
  assert.equal(confirmed.internalStatus, "driver_confirmed");
  assertCode("failed-precondition",
    () => action({...current, internalStatus: "driver_confirmed"}, "driver_accept", driver));
  assertCode("permission-denied",
    () => action(current, "driver_accept", {uid: "driver-2", role: "driver"}));
});

test("driver rejects an assignment, clearing the driver and recording the rejection", () => {
  const current = {
    ...order(),
    orderStatus: "preparing",
    internalStatus: "driver_assigned",
    driverId: driver.uid,
  };
  const rejected = action(current, "driver_reject", driver, {reason: "Vehicle issues"}).patch;
  assert.equal(rejected.driverId, "");
  assert.equal(rejected.internalStatus, "driver_assign_rejected");
  const list = rejected.rejectedDriverIds as Array<{driverId: string; reason: string}>;
  assert.equal(list.length, 1);
  assert.equal(list[0].driverId, driver.uid);
  assert.equal(list[0].reason, "Vehicle issues");
  // After the rejection clears the driverId, the same driver attempting pickup
  // is denied at the permission layer (no longer the assigned driver).
  assertCode("permission-denied", () => action({...current, ...rejected}, "driver_pickup", driver));
  assertCode("permission-denied",
    () => action(current, "driver_reject", {uid: "driver-2", role: "driver"}));
});

test("assign_driver permits restaurant or operator actors, including after a driver rejection", () => {
  const preparing = {...order(), orderStatus: "preparing", internalStatus: "preparing"};
  assert.doesNotThrow(() => applyOrderAction(preparing, "assign_driver", restaurant, {
    now, reason: "Assign own self-delivery driver", driverId: "driver-9",
  }));
  const reassigned = {...order(), orderStatus: "preparing", internalStatus: "driver_assign_rejected"};
  assert.doesNotThrow(() => applyOrderAction(reassigned, "assign_driver", operator, {
    now, reason: "Reassign after rejection", driverId: "driver-10",
  }));
  assertCode("permission-denied", () => applyOrderAction(preparing, "assign_driver", driver, {
    now, reason: "Drivers cannot assign", driverId: "driver-9",
  }));
  assertCode("failed-precondition", () => applyOrderAction(
    {...order(), orderStatus: "pending", internalStatus: "awaiting_restaurant"},
    "assign_driver", operator, {now, reason: "Too early", driverId: "driver-9"},
  ));
});

test("driver_pickup works both directly after assignment and after confirmation", () => {
  const assigned = {
    ...order(),
    orderStatus: "preparing",
    internalStatus: "driver_assigned",
    driverId: driver.uid,
  };
  assert.equal(action(assigned, "driver_pickup", driver).patch.customerStatus, "on_the_way");
  const confirmed = {
    ...order(),
    orderStatus: "preparing",
    internalStatus: "driver_confirmed",
    driverId: driver.uid,
  };
  assert.equal(action(confirmed, "driver_pickup", driver).patch.internalStatus, "picked_up");
});

test("restaurant completes paid takeaway orders once the food is marked ready", () => {
  const current = {
    ...order("wallet"),
    deliveryType: "take_away",
    orderStatus: "preparing",
    internalStatus: "driver_assigned",
    foodReady: true,
  };
  const completed = action(current, "restaurant_complete_takeaway", restaurant).patch;
  assert.equal(completed.orderStatus, "completed");
  assert.equal(completed.internalStatus, "completed");
  assertCode("failed-precondition", () => action(
    {...current, foodReady: false},
    "restaurant_complete_takeaway",
    restaurant,
  ));
  // A driver attempting a restaurant-only action is denied at the role layer.
  assertCode("permission-denied", () => action(current, "restaurant_complete_takeaway", driver));
});

test("cash takeaway completions report collection and await operator confirmation", () => {
  const current = {
    ...order(),
    deliveryType: "takeaway",
    orderStatus: "preparing",
    internalStatus: "food_ready",
    foodReady: true,
  };
  const reported = action(current, "restaurant_complete_takeaway", restaurant).patch;
  assert.equal(reported.orderStatus, undefined);
  assert.equal(reported.cashCollectionStatus, "reported");
  assert.equal(reported.internalStatus, "awaiting_cash_confirmation");
  const delivered = {...current, orderStatus: "on_the_way"};
  assertCode("failed-precondition",
    () => action(delivered, "restaurant_complete_takeaway", restaurant));
});

test("operator cash confirmation completes takeaway orders", () => {
  const current = {
    ...order(),
    deliveryType: "take_away",
    orderStatus: "preparing",
    internalStatus: "awaiting_cash_confirmation",
    cashCollectionStatus: "reported",
    foodReady: true,
  };
  const confirmed = action(current, "operator_confirm_cash", operator).patch;
  assert.equal(confirmed.paymentStatus, "paid");
  assert.equal(confirmed.orderStatus, "completed");
  assert.equal(confirmed.internalStatus, "completed");
});
