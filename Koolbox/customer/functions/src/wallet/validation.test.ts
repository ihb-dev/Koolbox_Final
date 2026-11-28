import * as assert from "node:assert/strict";
import {test} from "node:test";

import {
  formatMinorAmount,
  parseBalanceMinor,
  requireCustomerId,
  requireIdempotencyKey,
  requirePositiveMinorAmount,
  requireReason,
} from "./validation";

test("wallet amounts use safe integer minor units and enforce positive limits", () => {
  assert.equal(requirePositiveMinorAmount(1250, 5000), 1250);
  assert.throws(() => requirePositiveMinorAmount(0, 5000), /invalid-amount/);
  assert.throws(() => requirePositiveMinorAmount(5001, 5000), /invalid-amount/);
  assert.throws(() => requirePositiveMinorAmount(1.5, 5000), /invalid-amount/);
  assert.throws(() => requirePositiveMinorAmount(Number.MAX_SAFE_INTEGER + 1, Number.MAX_SAFE_INTEGER), /invalid-amount/);
});

test("idempotency keys and recipient identifiers are validated", () => {
  assert.equal(requireIdempotencyKey("transfer-request-123456"), "transfer-request-123456");
  assert.throws(() => requireIdempotencyKey("duplicate"), /invalid-idempotency-key/);
  assert.throws(() => requireCustomerId("sender", "sender"), /invalid-recipient/);
  assert.equal(requireReason("  manual adjustment  "), "manual adjustment");
  assert.throws(() => requireReason("no"), /invalid-reason/);
});

test("legacy string balances convert to and from exact minor units", () => {
  assert.equal(parseBalanceMinor("12.34"), 1234);
  assert.equal(parseBalanceMinor("12"), 1200);
  assert.equal(formatMinorAmount(1234), "12.34");
  assert.throws(() => parseBalanceMinor("-1"), /invalid-wallet-balance/);
  assert.throws(() => parseBalanceMinor("1.001"), /invalid-wallet-balance/);
});
