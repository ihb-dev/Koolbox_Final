import * as assert from "node:assert/strict";
import {test} from "node:test";

import {sanitizePublicCustomerSettings} from "./public_settings";

test("public customer settings exclude server credentials", () => {
  const result = sanitizePublicCustomerSettings({
    appName: "Legacy value",
    jsonFileURL: "must-not-be-returned",
    notification_senderId: "must-not-be-returned",
    smtp_password: "must-not-be-returned",
    mapSettings: {
      googleMapKey: "client-restricted-key",
      mapType: "Google Map",
      serviceAccount: "must-not-be-returned",
    },
  });

  assert.equal("jsonFileURL" in result, false);
  assert.equal("notification_senderId" in result, false);
  assert.equal("smtp_password" in result, false);
  assert.equal("appName" in result, false);
  assert.deepEqual(result.mapSettings, {
    googleMapKey: "client-restricted-key",
    mapType: "Google Map",
  });
});
