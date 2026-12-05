import * as assert from "node:assert/strict";
import {test} from "node:test";

import {
  enforceDriverZoneAssignmentPolicy,
  hasDriverAdminRole,
  normalizeDocuments,
  profilePatch,
  verifiedFrom,
} from "./driver_management";

test("only the driver-admin claim can manage driver accounts", () => {
  assert.equal(hasDriverAdminRole({orderAdmin: true}), true);
  assert.equal(hasDriverAdminRole({orderOperator: true}), false);
  assert.equal(hasDriverAdminRole({walletAdmin: true}), false);
  assert.equal(hasDriverAdminRole({orderAdmin: false, walletAdmin: true}), false);
});

test("driver profile allowlist drops client-controlled account, wallet, and verification flags", () => {
  const patch = profilePatch({
    firstName: "  Sam  ",
    active: true,
    isVerified: true,
    walletAmount: "999999.00",
    status: "free",
    driverId: "forged-id",
    verifyDocument: [{
      documentId: "license",
      documentImage: ["https://example.invalid/license.png"],
      isVerify: true,
    }],
    driverVehicleDetails: {
      vehicleTypeName: "bike",
      modelName: "M1",
      vehicleNumber: "A-123",
      isVerified: true,
    },
  });

  assert.equal(patch.firstName, "Sam");
  assert.equal("active" in patch, false);
  assert.equal("isVerified" in patch, false);
  assert.equal("walletAmount" in patch, false);
  assert.equal("status" in patch, false);
  assert.equal("driverId" in patch, false);
  assert.equal((patch.verifyDocument as Array<Record<string, unknown>>)[0].isVerify, true);
  assert.equal((patch.driverVehicleDetails as Record<string, unknown>).isVerified, false);
});

test("only platform administrators can assign or change driver coverage zones", () => {
  const adminPatch = profilePatch({zoneIds: ["zone-2", "zone-1"]});
  assert.doesNotThrow(() => enforceDriverZoneAssignmentPolicy(
    adminPatch, {zoneIds: ["zone-2", "zone-1"]}, undefined, true,
  ));
  assert.deepEqual(adminPatch.zoneIds, ["zone-2", "zone-1"]);

  const unassignedSelfPatch = profilePatch({zoneIds: []});
  assert.doesNotThrow(() => enforceDriverZoneAssignmentPolicy(
    unassignedSelfPatch, {zoneIds: []}, undefined, false,
  ));
  assert.equal("zoneIds" in unassignedSelfPatch, false);

  const unchangedPatch = profilePatch({zoneIds: ["zone-1", "zone-2"]});
  assert.doesNotThrow(() => enforceDriverZoneAssignmentPolicy(
    unchangedPatch, {zoneIds: ["zone-1", "zone-2"]}, {zoneIds: ["zone-2", "zone-1"]}, false,
  ));
  assert.equal("zoneIds" in unchangedPatch, false);

  for (const [profile, existing] of [
    [{zoneIds: ["zone-1"]}, undefined],
    [{zoneIds: ["zone-2"]}, {zoneIds: ["zone-1"]}],
    [{zoneIds: []}, {zoneIds: ["zone-1"]}],
  ] as const) {
    const patch = profilePatch(profile);
    assert.throws(() => enforceDriverZoneAssignmentPolicy(patch, profile, existing, false), {
      message: /Only a platform administrator/,
    });
  }
});

test("document verification fails closed for absent, incomplete, or unverified evidence", () => {
  const vehicle = {
    vehicleTypeName: "bike",
    modelName: "M1",
    vehicleNumber: "A-123",
    isVerified: true,
  };
  assert.equal(verifiedFrom({driverVehicleDetails: vehicle}, undefined, true, true), false);
  assert.equal(verifiedFrom({
    driverVehicleDetails: vehicle,
    verifyDocument: [{documentId: "license", documentImage: [], isVerify: true}],
  }, undefined, true, true), false);
  assert.equal(verifiedFrom({
    driverVehicleDetails: vehicle,
    verifyDocument: [{documentId: "license", documentImage: ["image-url"], isVerify: false}],
  }, undefined, true, true), false);
  assert.equal(verifiedFrom({
    driverVehicleDetails: {...vehicle, modelName: ""},
    verifyDocument: [{documentId: "license", documentImage: ["image-url"], isVerify: true}],
  }, undefined, true, true), false);
});

test("verified driver requires approved vehicle and non-empty document evidence", () => {
  const profile = {
    driverVehicleDetails: {
      vehicleTypeName: "bike",
      modelName: "M1",
      vehicleNumber: "A-123",
      isVerified: true,
    },
    verifyDocument: [{
      documentId: "license",
      documentImage: ["front-image", "back-image"],
      isVerify: true,
    }],
  };
  assert.equal(verifiedFrom(profile, undefined, true, true), true);
  assert.equal(verifiedFrom({}, undefined, false), true, "verification disabled by server policy");
});

test("normalized driver documents are bounded and reject malformed image payloads", () => {
  assert.deepEqual(normalizeDocuments([{
    documentId: "license",
    documentImage: ["front-image"],
    isVerify: true,
    isTwoSide: false,
  }]), [{
    documentId: "license",
    documentImage: ["front-image"],
    isVerify: true,
    isTwoSide: false,
  }]);
  assert.throws(() => normalizeDocuments([{documentId: "license", documentImage: [42]}]));
  assert.throws(() => normalizeDocuments([{documentId: "  ", documentImage: []}]));
  assert.throws(() => normalizeDocuments("not-a-list"));
});
