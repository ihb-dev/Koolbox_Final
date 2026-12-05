import * as assert from "node:assert/strict";
import {test} from "node:test";

import {normalizeEmailRequest, replaceTemplateValues} from "./email_queue";

test("transactional email requests accept only explicitly supported event types and identifiers", () => {
  assert.deepEqual(normalizeEmailRequest({type: "signup", to: "attacker@example.invalid", variables: {name: "spoof"}}), {
    type: "signup",
  });
  assert.deepEqual(normalizeEmailRequest({type: "refer_and_earn", referralCode: "invite-1"}), {
    type: "refer_and_earn", referralCode: "invite-1",
  });
  assert.throws(() => normalizeEmailRequest({type: "wallet_topup", to: "victim@example.invalid"}), {
    message: /Unsupported email type/,
  });
  assert.throws(() => normalizeEmailRequest({type: "order_delivered", orderId: ""}), {
    message: /valid orderId/,
  });
  assert.throws(() => normalizeEmailRequest({type: "restaurant_added", vendorId: "x".repeat(129)}), {
    message: /valid vendorId/,
  });
});

test("template values are HTML-escaped and cannot inject subject line breaks", () => {
  assert.equal(
    replaceTemplateValues("Hello {{name}}", {name: "<script>alert(1)</script>"}, true),
    "Hello &lt;script&gt;alert(1)&lt;/script&gt;",
  );
  assert.equal(replaceTemplateValues("Hi {{name}}", {name: "Ada\r\nBcc: victim@example.invalid"}, false), "Hi Ada  Bcc: victim@example.invalid");
});
