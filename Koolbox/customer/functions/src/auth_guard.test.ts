import * as assert from "node:assert/strict";
import {test} from "node:test";
import {hasRecentAuthentication, MAX_AUTH_AGE_FOR_SENSITIVE_ACTION_MS} from "./auth_guard";

test("recent-auth guard accepts fresh auth and rejects stale, future, or malformed auth times", () => {
  const now = 1_800_000_000_000;
  assert.equal(hasRecentAuthentication(now / 1000, now), true);
  assert.equal(hasRecentAuthentication((now - MAX_AUTH_AGE_FOR_SENSITIVE_ACTION_MS) / 1000, now), true);
  assert.equal(hasRecentAuthentication((now - MAX_AUTH_AGE_FOR_SENSITIVE_ACTION_MS - 1) / 1000, now), false);
  assert.equal(hasRecentAuthentication((now + 60_000) / 1000, now), false);
  assert.equal(hasRecentAuthentication(null, now), false);
});
