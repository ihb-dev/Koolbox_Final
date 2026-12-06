import * as assert from "node:assert/strict";
import {test} from "node:test";

import {
  sanitizePublicPartnerSettings,
  validateAdminSettingsPatch,
} from "./partner_settings";

test("public partner settings expose only safe display and feature flags", () => {
  const result = sanitizePublicPartnerSettings({
    appName: "Koolbox",
    restaurantAppColor: "#ff0000",
    isSelfDelivery: true,
    mapSettings: {mapType: "OSM Map", googleMapKey: "public-key-placeholder"},
    jsonFileURL: "service-account-link-placeholder",
    notification_senderId: "sender-id-placeholder",
    paypalSecret: "must-not-return",
    stripeSecret: "must-not-return",
    smtpPassword: "must-not-return",
  });

  assert.equal(result.appName, "Koolbox");
  assert.equal(result.isSelfDelivery, true);
  assert.deepEqual(result.mapSettings, {
    googleMapKey: "public-key-placeholder",
    mapType: "OSM Map",
  });
  assert.equal("jsonFileURL" in result, false);
  assert.equal("notification_senderId" in result, false);
  assert.equal("paypalSecret" in result, false);
  assert.equal("stripeSecret" in result, false);
  assert.equal("smtpPassword" in result, false);
});

test("admin settings patch accepts bounded allowlisted fields", () => {
  const patch = validateAdminSettingsPatch({
    appName: "Koolbox",
    isDeliveryCharge: false,
    mapSettings: {mapType: "OSM Map"},
  });
  assert.deepEqual(patch, {
    appName: "Koolbox",
    isDeliveryCharge: false,
    mapSettings: {mapType: "OSM Map"},
  });
});

test("admin settings patch rejects credentials and unknown fields", () => {
  assert.throws(() => validateAdminSettingsPatch({jsonFileURL: "not-allowed"}));
  assert.throws(() => validateAdminSettingsPatch({stripeSecret: "not-allowed"}));
  assert.throws(() => validateAdminSettingsPatch({mapSettings: {unexpected: "value"}}));
  assert.throws(() => validateAdminSettingsPatch({appName: "x".repeat(121)}));
});
