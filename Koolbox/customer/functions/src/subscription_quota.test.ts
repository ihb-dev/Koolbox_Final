import * as assert from "node:assert/strict";
import {test} from "node:test";

import {decrementSubscriptionQuota} from "./subscription_quota";

test("subscription quotas decrement only for enabled finite plans", () => {
  assert.equal(decrementSubscriptionQuota(true, "plan-1", "2"), "1");
  assert.equal(decrementSubscriptionQuota(true, "plan-1", 1), "0");
  assert.equal(decrementSubscriptionQuota(false, null, null), null);
  assert.equal(decrementSubscriptionQuota(true, "plan-1", "-1"), null);
  assert.equal(decrementSubscriptionQuota(true, "plan-1", "2", {
    expiresAt: {toDate: () => new Date("2030-01-01T00:00:00Z")},
    now: new Date("2029-01-01T00:00:00Z"),
  }), "1");
  assert.equal(decrementSubscriptionQuota(true, "plan-1", "2", {
    expiresAt: null,
    now: new Date("2029-01-01T00:00:00Z"),
  }), "1");
});

test("subscription quotas fail closed for missing plans, malformed state, and expired plans", () => {
  assert.throws(
    () => decrementSubscriptionQuota(true, "plan-1", "0"),
    /subscription-quota-exhausted/,
  );
  assert.throws(() => decrementSubscriptionQuota(true, "", "2"), /subscription-plan-required/);
  assert.throws(() => decrementSubscriptionQuota(true, "plan-1", null), /invalid-subscription-quota/);
  assert.throws(() => decrementSubscriptionQuota(undefined, "plan-1", "2"), /invalid-subscription-setting/);
  assert.throws(() => decrementSubscriptionQuota(true, "plan-1", "-1", {
    expiresAt: new Date("2025-01-01T00:00:00Z"),
    now: new Date("2026-01-01T00:00:00Z"),
  }), /subscription-expired/);
  assert.throws(() => decrementSubscriptionQuota(true, "plan-1", "2", {
    expiresAt: "not-a-timestamp",
  }), /invalid-subscription-expiry/);
  for (const value of ["-2", "invalid", 1.5]) {
    assert.throws(
      () => decrementSubscriptionQuota(true, "plan-1", value),
      /invalid-subscription-quota/,
    );
  }
});
