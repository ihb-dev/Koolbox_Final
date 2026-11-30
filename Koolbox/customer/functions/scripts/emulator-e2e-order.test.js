// KOOLBOX END-TO-END EMULATOR TESTS
// Real order journey across customer -> restaurant -> driver -> operator,
// against the Functions + Firestore + Auth emulators (never production).
// Run: npm run test:e2e  (functions must be built first via npm run build)
"use strict";
const assert = require("node:assert");
const admin = require("firebase-admin");

const PROJECT = process.env.GCLOUD_PROJECT || "demo-koolbox";
// Firebase CLI supplies the Auth and Firestore emulator hosts to exec, but
// does not currently export the Functions host. Its configured default is local.
const FN_HOST = process.env.FUNCTIONS_EMULATOR_HOST || "127.0.0.1:5001";
const AUTH_HOST = process.env.FIREBASE_AUTH_EMULATOR_HOST;
const FIRESTORE_HOST = process.env.FIRESTORE_EMULATOR_HOST;
assert.equal(PROJECT, "demo-koolbox", "E2E tests must use the demo-koolbox project");
for (const [name, host] of Object.entries({
  FUNCTIONS_EMULATOR_HOST: FN_HOST,
  FIREBASE_AUTH_EMULATOR_HOST: AUTH_HOST,
  FIRESTORE_EMULATOR_HOST: FIRESTORE_HOST,
})) {
  assert.ok(host && /^(127\.0\.0\.1|localhost):\d+$/.test(host),
    `${name} must point to a local emulator; refusing to run`);
}
admin.initializeApp({projectId: PROJECT});
const db = admin.firestore();
const fnBase = `http://${FN_HOST}/${PROJECT}/us-central1`;
// The Functions emulator accepts an unsigned mock App Check JWT when its
// emulator-only token verification bypass is enabled. This tests business
// logic, not real App Check verification. Never use this token in production.
const encode = (value) => Buffer.from(JSON.stringify(value)).toString("base64url");
const emulatorAppCheckToken = `${encode({alg: "none", typ: "JWT"})}.${encode({sub: "demo-app"})}.`;

function call(name, token, data) {
  return fetch(`${fnBase}/${name}`, {
    method: "POST",
    headers: {"Content-Type": "application/json", "Authorization": `Bearer ${token}`,
      "X-Firebase-AppCheck": emulatorAppCheckToken},
    body: JSON.stringify({data}),
  });
}
async function expectOk(name, token, data) {
  const res = await call(name, token, data);
  const body = await res.json().catch(() => ({}));
  if (!res.ok) {
    console.error("E2E_FAILURE", name, res.status, body.error?.status || "unknown", body.error?.message || "no message");
  }
  assert.ok(res.ok, `${name} expected success, got ${res.status}: ${JSON.stringify(body)}`);
  return body;
}
async function expectFail(name, token, data, codePart) {
  const res = await call(name, token, data);
  const body = await res.json().catch(() => ({}));
  const detail = JSON.stringify(body);
  assert.ok(!res.ok, `${name} expected failure (${codePart}), got success ${detail}`);
  // Callable wire status names use uppercase underscores (PERMISSION_DENIED),
  // while the SDK uses lowercase hyphens (permission-denied).
  const actualCode = String(body.error?.status || "").toLowerCase().replaceAll("_", "-");
  assert.equal(actualCode, codePart, `${name} expected ${codePart}, got ${detail}`);
  return body;
}
async function signUp(email) {
  const res = await fetch(`http://${AUTH_HOST}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo`, {
    method: "POST",
    headers: {"Content-Type": "application/json"},
    body: JSON.stringify({email, password: "KoolboxTest!101", returnSecureToken: true}),
  });
  const body = await res.json();
  assert.ok(body.localId, "auth signup failed: " + JSON.stringify(body));
  return {uid: body.localId, token: body.idToken};
}
async function doc(path) { return (await db.doc(path).get()).data() || {}; }

async function main() {
  console.log("[1/8] creating test identities (customer, owner, driver, operator)");
  const customer = await signUp("customer@koolbox.test");
  const customer2 = await signUp("customer2@koolbox.test");
  const owner = await signUp("owner@koolbox.test");
  const driver = await signUp("driver@koolbox.test");
  const operator = await signUp("operator@koolbox.test");
  await admin.auth().setCustomUserClaims(operator.uid, {orderOperator: true, walletAdmin: true, orderAdmin: true});
  // Claims are embedded in ID tokens. The token issued before the claim update
  // cannot authorize operator actions, so sign in again to obtain a fresh one.
  const operatorLogin = await fetch(`http://${AUTH_HOST}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo`, {
    method: "POST",
    headers: {"Content-Type": "application/json"},
    body: JSON.stringify({email: "operator@koolbox.test", password: "KoolboxTest!101", returnSecureToken: true}),
  });
  const operatorLoginBody = await operatorLogin.json();
  assert.ok(operatorLogin.ok && operatorLoginBody.idToken, "operator token refresh failed");
  operator.token = operatorLoginBody.idToken;

  console.log("[2/8] seeding shared deterministic test data");
  const area = [
    {latitude: 24.60, longitude: 46.60}, {latitude: 24.60, longitude: 46.80},
    {latitude: 24.80, longitude: 46.80}, {latitude: 24.80, longitude: 46.60},
  ];
  const batch = db.batch();
  batch.set(db.collection("customers").doc(customer.uid), {
    id: customer.uid, userType: "user", isActive: true, walletAmount: "250.00",
    firstName: "Test", lastName: "Customer", fcmToken: "",
    customerAddresses: [{id: "addr-1", address: "Test Street", location: {latitude: 24.7136, longitude: 46.6753}}],
  });
  batch.set(db.collection("customers").doc(customer2.uid), {
    id: customer2.uid, userType: "user", isActive: true, walletAmount: "100.00",
    firstName: "Second", lastName: "Customer", fcmToken: "",
  });
  batch.set(db.collection("owner").doc(owner.uid), {
    id: owner.uid, userType: "owner", active: true, isVerified: true,
    vendorId: "vendor-e2e", walletAmount: "0.00", firstName: "Rest", lastName: " Owner",
  });
  batch.set(db.collection("vendors").doc("vendor-e2e"), {
    id: "vendor-e2e", ownerId: owner.uid, active: true, isOnline: true,
    vendorName: "E2E Grill", isSelfDelivery: false,
    address: {location: {latitude: 24.7136, longitude: 46.6753}},
  });
  batch.set(db.collection("driver").doc(driver.uid), {
    driverId: driver.uid, active: true, isVerified: true, isOnline: true,
    status: "free", activeOrderIds: [], vendorId: "vendor-e2e",
    firstName: "Test", lastName: "Driver", fcmToken: "",
  });
  batch.set(db.collection("zones").doc("zone-e2e"), {id: "zone-e2e", status: true, area});
  batch.set(db.collection("product").doc("prod-burger"), {
    id: "prod-burger", vendorId: "vendor-e2e", inStock: true, productName: "Burger Meal",
    price: "45.50", discount: "0", taxes: [], addonsList: [], variationList: [], maxQuantity: 100,
  });
  await batch.commit();

  const cartItem = {productId: "prod-burger", vendorId: "vendor-e2e", quantity: 2};

  console.log("[3/8] JOURNEY A — wallet home delivery end-to-end");
  const a = await expectOk("createOrder", customer.token, {
    paymentType: "wallet", idempotencyKey: "e2e-a-create-key-aaaaaaaa",
    deliveryType: "home_delivery", items: [cartItem], tipMinor: 0,
    couponCode: "", cookingInstruction: "", deliveryInstruction: "",
    customerAddress: {id: "addr-1"},
  });
  const orderIdA = a.result.orderId;
  const afterPay = await doc(`customers/${customer.uid}`);
  assert.equal(afterPay.walletAmount, "159.00", "wallet should be 250.00 - 91.00 = 159.00, got " + afterPay.walletAmount);
  const dupA = await expectOk("createOrder", customer.token, {
    paymentType: "wallet", idempotencyKey: "e2e-a-create-key-aaaaaaaa",
    deliveryType: "home_delivery", items: [cartItem], tipMinor: 0,
    couponCode: "", cookingInstruction: "", deliveryInstruction: "",
    customerAddress: {id: "addr-1"},
  });
  assert.equal(dupA.result.orderId, orderIdA, "idempotency replay must return same order");
  assert.equal(dupA.result.duplicate, true, "idempotency replay must be flagged duplicate");

  await expectOk("transitionOrder", owner.token, {orderId: orderIdA, action: "restaurant_accept", idempotencyKey: "e2e-a-accept-key-aaaaaaaa"});
  await expectOk("transitionOrder", owner.token, {orderId: orderIdA, action: "restaurant_ready", idempotencyKey: "e2e-a-ready-key-aaaaaaaa"});
  await expectFail("transitionOrder", customer.token, {orderId: orderIdA, action: "assign_driver", driverId: driver.uid, idempotencyKey: "e2e-a-assign-key-aaaaaaaa"}, "permission-denied");
  await expectOk("transitionOrder", owner.token, {orderId: orderIdA, action: "assign_driver", driverId: driver.uid, idempotencyKey: "e2e-a-assign-key-aaaaaaaa"});
  const driverDoc = await doc(`driver/${driver.uid}`);
  assert.ok((driverDoc.activeOrderIds || []).includes(orderIdA), "assign_driver must add the order to driver.activeOrderIds");

  console.log("[4/8] driver leg + wallet-order completion");
  await expectOk("transitionOrder", driver.token, {orderId: orderIdA, action: "driver_accept", idempotencyKey: "e2e-a-daccept-key-aaaaaaa"});
  await expectFail("transitionOrder", driver.token, {orderId: orderIdA, action: "operator_confirm_cash", idempotencyKey: "e2e-a-cash-key-aaaaaaaaa"}, "permission-denied");
  await expectOk("transitionOrder", driver.token, {orderId: orderIdA, action: "driver_pickup", idempotencyKey: "e2e-a-pickup-key-aaaaaaa"});
  await expectFail("transitionOrder", driver.token, {orderId: orderIdA, action: "driver_pickup", idempotencyKey: "e2e-a-pickup-key-bbbbbbb"}, "failed-precondition");
  await expectOk("transitionOrder", driver.token, {orderId: orderIdA, action: "driver_report_delivery", idempotencyKey: "e2e-a-deliver-key-aaaaaaa"});
  await expectOk("transitionOrder", customer.token, {orderId: orderIdA, action: "customer_confirm_receipt", idempotencyKey: "e2e-a-confirm-key-aaaaaaa"});
  const doneA = await doc(`orders/${orderIdA}`);
  assert.equal(doneA.orderStatus, "completed");
  assert.equal((await doc(`customers/${customer.uid}`)).walletAmount, "159.00", "wallet order must not charge again on completion");

  console.log("[5/8] JOURNEY B — cash on delivery with operator cash confirmation");
  const b = await expectOk("createOrder", customer.token, {
    paymentType: "cash_on_delivery", idempotencyKey: "e2e-b-create-key-bbbbbbbb",
    deliveryType: "home_delivery", items: [cartItem], tipMinor: 0,
    couponCode: "", cookingInstruction: "", deliveryInstruction: "",
    customerAddress: {id: "addr-1"},
  });
  const orderIdB = b.result.orderId;
  await expectOk("transitionOrder", owner.token, {orderId: orderIdB, action: "restaurant_accept", idempotencyKey: "e2e-b-accept-key-bbbbbbbb"});
  await expectOk("transitionOrder", owner.token, {orderId: orderIdB, action: "assign_driver", driverId: driver.uid, idempotencyKey: "e2e-b-assign-key-bbbbbbbb"});
  await expectOk("transitionOrder", driver.token, {orderId: orderIdB, action: "driver_accept", idempotencyKey: "e2e-b-daccept-key-bbbbbbb"});
  await expectOk("transitionOrder", driver.token, {orderId: orderIdB, action: "driver_pickup", idempotencyKey: "e2e-b-pickup-key-bbbbbbb"});
  await expectOk("transitionOrder", driver.token, {orderId: orderIdB, action: "driver_report_delivery", idempotencyKey: "e2e-b-deliver-key-bbbbbbb"});
  await expectOk("transitionOrder", customer.token, {orderId: orderIdB, action: "customer_confirm_receipt", idempotencyKey: "e2e-b-confirm-key-bbbbbbb"});
  let orderB = await doc(`orders/${orderIdB}`);
  assert.equal(orderB.orderStatus, "on_the_way", "COD order must await cash confirmation before completing");
  await expectFail("transitionOrder", driver.token, {orderId: orderIdB, action: "operator_confirm_cash", idempotencyKey: "e2e-b-cash-key-bbbbbbb"}, "permission-denied");
  await expectOk("transitionOrder", driver.token, {orderId: orderIdB, action: "driver_report_cash", idempotencyKey: "e2e-b-cashrep-key-bbbbbb"});
  await expectOk("transitionOrder", operator.token, {orderId: orderIdB, action: "operator_confirm_cash", idempotencyKey: "e2e-b-cashcnf-key-bbbbbb"});
  orderB = await doc(`orders/${orderIdB}`);
  assert.equal(orderB.orderStatus, "completed");
  assert.equal(orderB.paymentState, "paid");

  console.log("[6/8] JOURNEY C — restaurant rejection of a paid wallet order refunds atomically");
  const beforeOrderC = (await doc(`customers/${customer.uid}`)).walletAmount;
  assert.equal(beforeOrderC, "159.00", "COD journey must not alter the wallet");
  const c = await expectOk("createOrder", customer.token, {
    paymentType: "wallet", idempotencyKey: "e2e-c-create-key-cccccccc",
    deliveryType: "home_delivery", items: [cartItem], tipMinor: 0,
    couponCode: "", cookingInstruction: "", deliveryInstruction: "",
    customerAddress: {id: "addr-1"},
  });
  const orderIdC = c.result.orderId;
  const beforeReject = (await doc(`customers/${customer.uid}`)).walletAmount;
  await expectOk("transitionOrder", owner.token, {orderId: orderIdC, action: "restaurant_reject", idempotencyKey: "e2e-c-reject-key-cccccccc", reason: "Out of stock for e2e test"});
  const afterReject = (await doc(`customers/${customer.uid}`)).walletAmount;
  assert.equal(beforeReject, "68.00", "the third order should debit 91.00");
  assert.equal(afterReject, beforeOrderC, `wallet must be fully refunded, was ${beforeReject} -> ${afterReject}`);
  const orderC = await doc(`orders/${orderIdC}`);
  assert.equal(orderC.orderStatus, "cancelled");
  assert.equal(orderC.refundStatus, "refunded");

  console.log("[7/8] wallet transfers — customer authorized, restaurant + driver denied");
  await expectOk("transferWallet", customer.token, {recipientId: customer2.uid, amountMinor: 1000, idempotencyKey: "e2e-transfer-key-dddddddd"});
  const t1 = await doc(`customers/${customer.uid}`);
  const t2 = await doc(`customers/${customer2.uid}`);
  assert.equal(t1.walletAmount, "149.00", "sender 159.00 - 10.00");
  assert.equal(t2.walletAmount, "110.00", "recipient 100.00 + 10.00");
  await expectFail("transferWallet", owner.token, {recipientId: customer2.uid, amountMinor: 500, idempotencyKey: "e2e-transfer-key-eeeeeeee"}, "failed-precondition");
  await expectFail("transferWallet", driver.token, {recipientId: customer2.uid, amountMinor: 500, idempotencyKey: "e2e-transfer-key-ffffffff"}, "failed-precondition");

  await expectOk("adminCreditWallet", operator.token, {recipientId: customer2.uid, amountMinor: 2500, idempotencyKey: "e2e-credit-key-gggggggg", reason: "E2E customer goodwill credit"});
  assert.equal((await doc(`customers/${customer2.uid}`)).walletAmount, "135.00", "operator credit 110.00 + 25.00");
  await expectFail("adminCreditWallet", owner.token, {recipientId: customer2.uid, amountMinor: 2500, idempotencyKey: "e2e-credit-key-hhhhhhh", reason: "must be denied"}, "permission-denied");

  console.log("[8/8] ledger + notification checks");
  const ledger = await db.collection("wallet_transaction").where("userId", "==", customer.uid).get();
  assert.ok(ledger.size >= 3, `expected wallet ledger entries, got ${ledger.size}`);
  const notifs = await db.collection("notification").where("customerId", "==", customer.uid).get();
  assert.ok(notifs.size >= 3, `expected order notifications, got ${notifs.size}`);
  const opDocs = await db.collection("order_operations").get();
  assert.ok(opDocs.size >= 3, `expected order operation audit docs, got ${opDocs.size}`);

  console.log("ALL E2E SCENARIOS PASSED");
}

main().catch((error) => {
  console.error("E2E FAILURE:", error.message);
  process.exit(1);
});
