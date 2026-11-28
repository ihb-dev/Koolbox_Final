"use strict";

const admin = require("firebase-admin");

async function main() {
  const uid = process.argv[2];
  const role = process.argv[3] || "walletAdmin";
  if (!/^[A-Za-z][A-Za-z0-9_-]{5,127}$/.test(uid || "")) {
    throw new Error("Usage: node scripts/set-wallet-admin.js <firebase-auth-uid> [walletAdmin|orderOperator]");
  }
  if (role !== "walletAdmin" && role !== "orderOperator") {
    throw new Error("Role must be walletAdmin or orderOperator.");
  }
  admin.initializeApp();
  const user = await admin.auth().getUser(uid);
  const claims = {...(user.customClaims || {})};
  if (role === "walletAdmin") claims.walletAdmin = true;
  if (role === "orderOperator") claims.orderOperator = true;
  await admin.auth().setCustomUserClaims(uid, claims);
  console.log(`Set ${role}=true for Firebase user ${uid}`);
}

main().catch((error) => {
  console.error(error instanceof Error ? error.message : String(error));
  process.exit(1);
});
