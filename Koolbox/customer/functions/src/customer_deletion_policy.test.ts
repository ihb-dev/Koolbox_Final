import * as assert from "node:assert/strict";
import {test} from "node:test";
import {customerDeletionBlocker} from "./customer_deletion_policy";

test("customer account deletion is blocked for invalid or non-zero wallet balances", () => {
  assert.equal(customerDeletionBlocker("0.00", []), null);
  assert.match(customerDeletionBlocker("12.34", []) ?? "", /wallet balance/i);
  assert.match(customerDeletionBlocker("not-a-balance", []) ?? "", /could not be verified/i);
});

test("customer account deletion is blocked for active legacy and canonical orders", () => {
  for (const status of ["pending", "preparing", "on_the_way", "order_pending", "order_accepted", "driver_assigned", "driver_picked"]) {
    assert.match(customerDeletionBlocker("0", [status]) ?? "", /active orders/i);
  }
  for (const status of ["completed", "cancelled", "order_complete", "order_cancel", "order_rejected"]) {
    assert.equal(customerDeletionBlocker("0", [status]), null);
  }
});
