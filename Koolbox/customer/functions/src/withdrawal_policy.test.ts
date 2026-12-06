import * as assert from "node:assert/strict";
import {test} from "node:test";

import {
  parseMinimumWithdrawalMinor,
  parseWithdrawalAmountMinor,
  parseWithdrawalTerminalStatus,
} from "./withdrawal_policy";

test("withdrawal amounts are validated and converted to minor units", () => {
  assert.equal(parseWithdrawalAmountMinor("12.34"), 1234);
  assert.equal(parseWithdrawalAmountMinor(5), 500);
  assert.equal(parseMinimumWithdrawalMinor("100"), 10_000);
  assert.equal(parseMinimumWithdrawalMinor(undefined), 0);
});

test("invalid or zero withdrawal amounts are rejected", () => {
  for (const value of [undefined, null, "", "0", 0, "-1", "1.001", "Infinity", "NaN", {}, true]) {
    assert.throws(() => parseWithdrawalAmountMinor(value), /invalid-withdrawal-amount/);
  }
  assert.throws(() => parseMinimumWithdrawalMinor("invalid"), /invalid-withdrawal-minimum/);
});

test("only terminal payout outcomes may be requested by an administrator", () => {
  assert.equal(parseWithdrawalTerminalStatus("Complete"), "Complete");
  assert.equal(parseWithdrawalTerminalStatus("Rejected"), "Rejected");
  for (const value of ["Pending", "processing", "", null, 2]) {
    assert.throws(() => parseWithdrawalTerminalStatus(value), /invalid-withdrawal-status/);
  }
});
