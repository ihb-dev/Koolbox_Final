"use strict";

const admin = require("firebase-admin");

const ROLES = new Set(["orderOperator", "orderAdmin", "walletAdmin"]);

async function main() {
  const uid = process.argv[2];
  const role = process.argv[3];
  if (!/^[A-Za-z][A-Za-z0-9_-]{5,127}$/.test(uid || "") || !ROLES.has(role)) {
    throw new Error("Usage: node scripts/set-platform-role.js <firebase-auth-uid> <orderOperator|orderAdmin|walletAdmin>");
  }
  admin.initializeApp();
  const user = await admin.auth().getUser(uid);
  const claims = {...(user.customClaims || {})};
  claims[role] = true;
  await admin.auth().setCustomUserClaims(uid, claims);
  console.log(`Set ${role}=true for Firebase user ${uid}`);
}

main().catch((error) => {
  console.error(error instanceof Error ? error.message : String(error));
  process.exit(1);
});
