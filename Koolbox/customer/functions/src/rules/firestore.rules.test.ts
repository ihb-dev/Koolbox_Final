import * as assert from "node:assert/strict";
import {after, before, test} from "node:test";

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import {
  collection,
  doc,
  deleteDoc,
  getDoc,
  getDocs,
  query,
  runTransaction,
  setDoc,
  Timestamp,
  updateDoc,
  where,
} from "firebase/firestore";
import {readFileSync} from "node:fs";

let environment!: RulesTestEnvironment;

before(async () => {
  environment = await initializeTestEnvironment({
    projectId: "demo-koolbox",
    firestore: {
      rules: readFileSync("../firestore.rules", "utf8"),
    },
  });
  await environment.withSecurityRulesDisabled(async (context) => {
    const firestore = context.firestore();
    await setDoc(doc(firestore, "customers/customer-1"), {
      id: "customer-1",
      userType: "user",
      walletAmount: "20.00",
      isActive: true,
    });
    await setDoc(doc(firestore, "customers/customer-2"), {
      id: "customer-2",
      userType: "user",
      walletAmount: "5.00",
      isActive: true,
    });
    await setDoc(doc(firestore, "vendors/vendor-1"), {
      ownerId: "restaurant-owner",
    });
    await setDoc(doc(firestore, "vendors/vendor-2"), {
      ownerId: "other-owner",
    });
    await setDoc(doc(firestore, "owner/restaurant-owner"), {
      id: "restaurant-owner",
      userType: "owner",
      active: true,
      isVerified: true,
      vendorId: "",
      walletAmount: "0.00",
      subscriptionPlanId: null,
      subscriptionPlan: null,
      subscriptionExpiryDate: null,
      remainingOrders: null,
      remainingProducts: null,
    });
    await setDoc(doc(firestore, "product/product-1"), {
      vendorId: "vendor-1",
      productName: "Test product",
    });
    await setDoc(doc(firestore, "driver/driver-1"), {
      driverId: "driver-1", vendorId: "vendor-1", walletAmount: "0.00",
      location: {latitude: 24.7, longitude: 46.7},
    });
    await setDoc(doc(firestore, "orders/order-1"), {
      id: "order-1",
      customerId: "customer-1",
      vendorId: "vendor-1",
      driverId: "driver-1",
      orderStatus: "pending",
      paymentStatus: "unpaid",
    });
    await setDoc(doc(firestore, "wallet_transaction/ledger-1"), {
      userId: "customer-1",
      amount: "5.00",
    });
    await setDoc(doc(firestore, "bank_details/owner-bank"), {
      id: "owner-bank", ownerId: "restaurant-owner", holderName: "Owner",
      accountNumber: "1111", bankName: "Test Bank",
    });
    await setDoc(doc(firestore, "bank_details/driver-bank"), {
      id: "driver-bank", driverId: "driver-1", holderName: "Driver",
      accountNumber: "2222", bankName: "Test Bank",
    });
    await setDoc(doc(firestore, "withdrawal_history/owner-withdrawal"), {
      id: "owner-withdrawal", ownerId: "restaurant-owner", driverId: null,
      type: "restaurant", paymentStatus: "Pending", amount: "10.00",
    });
    await setDoc(doc(firestore, "withdrawal_history/driver-withdrawal"), {
      id: "driver-withdrawal", ownerId: null, driverId: "driver-1",
      type: "driver", paymentStatus: "Pending", amount: "10.00",
    });
    await setDoc(doc(firestore, "admin/admin-1"), {
      id: "admin-1", isActive: true, roleId: "admin-role", fcmToken: "old-admin-token",
    });
    await setDoc(doc(firestore, "admin/owner-admin"), {
      id: "owner-admin", isActive: true,
      roleId: "e6b30c67-8bcf-4971-aaf7-b5e23284b77b",
    });
    await setDoc(doc(firestore, "settings/landing_page"), {
      brandName: "Draft Koolbox", isPublished: false,
    });
    await setDoc(doc(firestore, "settings/demo_setting"), {isDemo: true});
    await setDoc(doc(firestore, "admin/inactive-admin"), {
      id: "inactive-admin", isActive: false, roleId: "admin-role",
    });
    await setDoc(doc(firestore, "role_permissions/admin-role"), {name: "admin", isEdit: true});
    await setDoc(doc(firestore, "role_permissions/other-role"), {name: "other", isEdit: true});
    await setDoc(doc(firestore, "role_permissions/e6b30c67-8bcf-4971-aaf7-b5e23284b77b"), {
      name: "owner-admin",
    });
    await setDoc(doc(firestore, "employee/support-agent"), {
      id: "support-agent",
      isActive: true,
    });
    await setDoc(doc(firestore, "help_support_chat/ticket-1"), {
      id: "ticket-1",
      userId: "customer-1",
      status: "active",
    });
    await setDoc(doc(firestore, "settings/constant"), {
      jsonFileURL: "service-account-url",
      smtpPassword: "smtp-password",
    });
    await setDoc(doc(firestore, "settings/payment"), {
      providerStatus: "disabled",
    });
    await setDoc(doc(firestore, "settings/smtp_settings"), {
      password: "smtp-password",
    });
    await setDoc(doc(firestore, "settings/ai_settings"), {
      apiKey: "ai-provider-secret",
    });
    await setDoc(doc(firestore, "settings/help_support"), {
      reasons: [],
    });
    await setDoc(doc(firestore, "settings/reward_setting"), {
      isEnabled: true,
    });
    await setDoc(doc(firestore, "email_template/signup"), {
      body: "private email template",
    });
    await setDoc(doc(firestore, "notification/customer-notice"), {
      id: "customer-notice",
      customerId: "customer-1",
      ownerId: "",
      driverId: "",
      employeeId: "",
      senderId: "customer-2",
      isRead: false,
    });
    await setDoc(doc(firestore, "notification/owner-notice"), {
      id: "owner-notice",
      customerId: "",
      ownerId: "restaurant-owner",
      driverId: "",
      employeeId: "",
      senderId: "customer-1",
      isRead: false,
    });
  });
});

after(async () => {
  await environment.cleanup();
});

test("admin login can read its own account and active admins can load role metadata", async () => {
  const adminDb = environment.authenticatedContext("admin-1").firestore();
  const inactiveDb = environment.authenticatedContext("inactive-admin").firestore();
  const strangerDb = environment.authenticatedContext("customer-1").firestore();
  const anonymousDb = environment.unauthenticatedContext().firestore();

  await assertSucceeds(getDoc(doc(adminDb, "admin/admin-1")));
  await assertSucceeds(getDoc(doc(adminDb, "role_permissions/admin-role")));
  await assertSucceeds(getDoc(doc(adminDb, "role_permissions/other-role")));
  const editableRoles = await assertSucceeds(getDocs(query(
    collection(adminDb, "role_permissions"), where("isEdit", "==", true),
  )));
  assert.equal(editableRoles.size, 2);
  await assertFails(getDoc(doc(adminDb, "admin/inactive-admin")));
  await assertFails(getDoc(doc(inactiveDb, "role_permissions/admin-role")));
  await assertFails(getDoc(doc(strangerDb, "admin/admin-1")));
  await assertFails(getDoc(doc(strangerDb, "role_permissions/admin-role")));
  await assertFails(getDocs(collection(strangerDb, "role_permissions")));
  await assertFails(getDoc(doc(anonymousDb, "admin/admin-1")));
  await assertFails(setDoc(doc(strangerDb, "admin/customer-1"), {
    isActive: true, roleId: "admin-role",
  }));
  await assertSucceeds(updateDoc(doc(adminDb, "admin/admin-1"), {fcmToken: "refreshed-admin-token"}));
  await assertFails(updateDoc(doc(adminDb, "admin/admin-1"), {roleId: "other-role"}));
  await assertFails(updateDoc(doc(adminDb, "admin/admin-1"), {isActive: false}));
  await assertFails(updateDoc(doc(adminDb, "role_permissions/admin-role"), {name: "changed"}));
});

test("only active admins may read demo mode settings", async () => {
  const activeAdmin = environment.authenticatedContext("admin-1").firestore();
  const ownerAdmin = environment.authenticatedContext("owner-admin").firestore();
  const customer = environment.authenticatedContext("customer-1").firestore();
  const anonymous = environment.unauthenticatedContext().firestore();
  const path = "settings/demo_setting";

  await assertSucceeds(getDoc(doc(activeAdmin, path)));
  await assertSucceeds(getDoc(doc(ownerAdmin, path)));
  await assertFails(getDoc(doc(customer, path)));
  await assertFails(getDoc(doc(anonymous, path)));
  await assertFails(updateDoc(doc(activeAdmin, path), {isDemo: false}));
});

test("only the fixed super-admin can manage non-root role permissions", async () => {
  const superAdmin = environment.authenticatedContext("owner-admin").firestore();
  const regularAdmin = environment.authenticatedContext("admin-1").firestore();
  const rootRole = "e6b30c67-8bcf-4971-aaf7-b5e23284b77b";

  await assertSucceeds(getDocs(collection(superAdmin, "role_permissions")));
  await assertSucceeds(getDoc(doc(superAdmin, "role_permissions/other-role")));
  await assertSucceeds(setDoc(doc(superAdmin, "role_permissions/new-role"), {name: "new role"}));
  await assertSucceeds(updateDoc(doc(superAdmin, "role_permissions/new-role"), {name: "updated role"}));
  await assertSucceeds(deleteDoc(doc(superAdmin, "role_permissions/new-role")));
  await assertFails(updateDoc(doc(superAdmin, `role_permissions/${rootRole}`), {name: "tampered"}));
  await assertFails(deleteDoc(doc(superAdmin, `role_permissions/${rootRole}`)));

  await assertSucceeds(getDocs(collection(regularAdmin, "role_permissions")));
  await assertSucceeds(getDoc(doc(regularAdmin, "role_permissions/other-role")));
  await assertFails(setDoc(doc(regularAdmin, "role_permissions/forged-role"), {name: "forged"}));
  await assertFails(updateDoc(doc(regularAdmin, "role_permissions/admin-role"), {name: "tampered"}));
  await assertFails(deleteDoc(doc(regularAdmin, "role_permissions/admin-role")));
});

test("new customers cannot seed their own wallet or reward points", async () => {
  const newDb = environment.authenticatedContext("new-customer").firestore();
  const profile = doc(newDb, "customers/new-customer");
  const base = {id: "new-customer", userType: "user", walletAmount: "0.0"};
  await assertFails(setDoc(profile, {...base, walletAmount: "1000.00"}));
  await assertFails(setDoc(profile, {...base, rewardPoints: "5000"}));
  await assertSucceeds(setDoc(profile, {...base, rewardPoints: null}));
  await assertFails(updateDoc(profile, {rewardPoints: "5000"}));
});

test("Google profile transaction creates once and preserves existing details", async () => {
  const db = environment.authenticatedContext("google-profile-test", {
    firebase: {sign_in_provider: "google.com"},
  }).firestore();
  const ref = doc(db, "customers/google-profile-test");
  const initial = {
    id: "google-profile-test", uid: "google-profile-test",
    email: "test@example.invalid", displayName: "Google Test", photoURL: "",
    firstName: "Google Test", lastName: "", profilePic: "", loginType: "google",
    userType: "user", isActive: true, walletAmount: "0.0", rewardPoints: "0",
  };
  const ensure = () => runTransaction(db, async (tx) => {
    const snapshot = await tx.get(ref);
    if (!snapshot.exists()) tx.set(ref, initial);
  });
  await assertSucceeds(ensure());
  await assertSucceeds(updateDoc(ref, {firstName: "Custom name"}));
  await assertSucceeds(ensure());
  const saved = (await assertSucceeds(getDoc(ref))).data();
  assert.equal(saved?.firstName, "Custom name");
  assert.equal(saved?.uid, "google-profile-test");
  assert.equal(saved?.walletAmount, "0.0");
  const other = environment.authenticatedContext("other-google-user").firestore();
  await assertFails(getDoc(doc(other, "customers/google-profile-test")));
});

test("customers cannot change their wallet or identity-controlled fields", async () => {
  const firestore = environment.authenticatedContext("customer-1").firestore();
  await assertSucceeds(updateDoc(doc(firestore, "customers/customer-1"), {
    firstName: "Updated",
  }));
  await assertFails(updateDoc(doc(firestore, "customers/customer-1"), {
    walletAmount: "1000.00",
  }));
  await assertFails(updateDoc(doc(firestore, "customers/customer-1"), {
    userType: "admin",
  }));
  await assertFails(updateDoc(doc(firestore, "customers/customer-1"), {
    id: "customer-2",
  }));
  await assertFails(updateDoc(doc(firestore, "customers/customer-1"), {
    uid: "customer-2",
  }));
});

test("active product owners may edit menu fields but not ratings or identity", async () => {
  const ownerDb = environment.authenticatedContext("restaurant-owner").firestore();
  const otherDb = environment.authenticatedContext("other-owner").firestore();
  const product = doc(ownerDb, "product/product-1");

  await assertSucceeds(updateDoc(product, {productName: "Updated product"}));
  await assertSucceeds(updateDoc(product, {price: "12.50"}));
  await assertFails(updateDoc(product, {vendorId: "vendor-2"}));
  await assertFails(updateDoc(product, {reviewSum: "999999"}));
  await assertFails(updateDoc(product, {reviewCount: "999999"}));
  await assertFails(updateDoc(product, {likedUser: ["restaurant-owner"]}));
  await assertFails(updateDoc(doc(otherDb, "product/product-1"), {
    productName: "Unauthorized update",
  }));
  await assertFails(deleteDoc(doc(otherDb, "product/product-1")));
  await assertFails(setDoc(doc(otherDb, "product/forged-product"), {
    vendorId: "vendor-1", productName: "Forged",
  }));
  await assertFails(setDoc(doc(ownerDb, "product/own-product"), {
    vendorId: "vendor-1", productName: "Owned",
  }));

  await environment.withSecurityRulesDisabled(async (context) => {
    await updateDoc(doc(context.firestore(), "owner/restaurant-owner"), {isVerified: false});
  });
  await assertFails(updateDoc(product, {productName: "Suspended edit"}));
});

test("order and wallet ledger writes remain server-only", async () => {
  const firestore = environment.authenticatedContext("customer-1").firestore();
  await assertFails(setDoc(doc(firestore, "orders/fake-order"), {
    customerId: "customer-1",
    orderStatus: "completed",
    paymentStatus: "paid",
  }));
  await assertFails(updateDoc(doc(firestore, "orders/order-1"), {
    orderStatus: "completed",
    paymentStatus: "paid",
  }));
  await assertFails(deleteDoc(doc(firestore, "orders/order-1")));
  await assertFails(setDoc(doc(firestore, "wallet_transaction/fake-ledger"), {
    userId: "customer-1",
    amount: "1000.00",
  }));
});

test("restaurant owners cannot create or change subscription entitlements from the client", async () => {
  const ownerDb = environment.authenticatedContext("restaurant-owner").firestore();
  const owner = doc(ownerDb, "owner/restaurant-owner");

  await assertFails(updateDoc(owner, {subscriptionPlanId: "paid-plan"}));
  await assertFails(updateDoc(owner, {subscriptionExpiryDate: Timestamp.fromDate(new Date("2035-01-01T00:00:00Z"))}));
  await assertFails(updateDoc(owner, {subscriptionPlan: {id: "paid-plan", type: "paid"}}));
  await assertFails(updateDoc(owner, {remainingOrders: "999", remainingProducts: "999"}));
  await assertSucceeds(updateDoc(owner, {vendorId: "vendor-1"}));
  await assertFails(updateDoc(owner, {vendorId: "vendor-2"}));
  await assertFails(setDoc(doc(ownerDb, "subscription_history/forged-history"), {
    ownerId: "restaurant-owner",
    subscriptionPlanId: "paid-plan",
    amount: "0",
  }));

  await assertSucceeds(setDoc(doc(ownerDb, "owner/new-owner"), {
    id: "new-owner",
    userType: "owner",
    walletAmount: "0.00",
  }));
  await assertFails(setDoc(doc(ownerDb, "owner/forged-owner"), {
    id: "forged-owner",
    userType: "owner",
    walletAmount: "0.00",
    subscriptionPlanId: "paid-plan",
    subscriptionPlan: {id: "paid-plan", type: "paid"},
  }));
});

test("order reads are scoped to customer, assigned driver, restaurant owner, and authorized operators", async () => {
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const otherCustomerDb = environment.authenticatedContext("customer-2").firestore();
  const driverDb = environment.authenticatedContext("driver-1").firestore();
  const restaurantDb = environment.authenticatedContext("restaurant-owner").firestore();
  const operatorDb = environment.authenticatedContext("operator-1", {
    orderOperator: true,
  }).firestore();
  const walletAdminDb = environment.authenticatedContext("wallet-admin-1", {
    walletAdmin: true,
  }).firestore();

  await assertSucceeds(getDoc(doc(customerDb, "orders/order-1")));
  await assertFails(getDoc(doc(otherCustomerDb, "orders/order-1")));
  await assertSucceeds(getDoc(doc(driverDb, "orders/order-1")));
  await assertSucceeds(getDoc(doc(restaurantDb, "orders/order-1")));
  await assertSucceeds(getDoc(doc(operatorDb, "orders/order-1")));
  await assertFails(getDoc(doc(walletAdminDb, "orders/order-1")));
});

test("delivery code secrets cannot be read or written directly by app clients", async () => {
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const driverDb = environment.authenticatedContext("driver-1").firestore();
  await assertFails(getDoc(doc(customerDb, "order_delivery_secrets/order-1")));
  await assertFails(getDoc(doc(driverDb, "order_delivery_secrets/order-1")));
  await assertFails(setDoc(doc(customerDb, "order_delivery_secrets/order-1"), {
    customerId: "customer-1", otp: "1234",
  }));
});

test("driver profiles can only be created through the trusted provisioning callable", async () => {
  const driverDb = environment.authenticatedContext("new-driver").firestore();
  await assertFails(setDoc(doc(driverDb, "driver/new-driver"), {
    driverId: "new-driver",
    userType: "driver",
    walletAmount: "0.00",
    active: false,
    isVerified: false,
    status: "free",
    activeOrderIds: [],
  }));
});

test("drivers cannot mutate server-owned assignment status or active order IDs", async () => {
  const driverDb = environment.authenticatedContext("driver-1").firestore();
  const driverRef = doc(driverDb, "driver/driver-1");
  await assertFails(updateDoc(driverRef, {status: "busy"}));
  await assertFails(updateDoc(driverRef, {activeOrderIds: ["order-1"]}));
  await assertFails(updateDoc(driverRef, {zoneIds: ["forged-zone"]}));
  await assertFails(updateDoc(driverRef, {isVerified: true}));
  await assertFails(updateDoc(driverRef, {verifyDocument: [{documentId: "fake", isVerify: true}]}));
  await assertFails(updateDoc(driverRef, {driverVehicleDetails: {isVerified: true}}));
  await assertFails(updateDoc(driverRef, {accountRemovedAt: Timestamp.now()}));
  await assertFails(deleteDoc(driverRef));
  await assertSucceeds(updateDoc(driverRef, {isOnline: true}));
  await assertSucceeds(updateDoc(driverRef, {firstName: "Updated"}));
});

test("customer tracking must not expose the driver's private document", async () => {
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const otherDb = environment.authenticatedContext("customer-2").firestore();
  const driverDb = environment.authenticatedContext("driver-1").firestore();
  const ownerDb = environment.authenticatedContext("restaurant-owner").firestore();
  await assertFails(getDoc(doc(customerDb, "driver/driver-1")));
  await assertFails(getDoc(doc(otherDb, "driver/driver-1")));
  await assertSucceeds(getDoc(doc(driverDb, "driver/driver-1")));
  await assertSucceeds(getDoc(doc(ownerDb, "driver/driver-1")));
});

test("referrals cannot grant credit or create server-managed records", async () => {
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const otherDb = environment.authenticatedContext("customer-2").firestore();
  await assertFails(setDoc(doc(customerDb, "referral/customer-1"), {
    userId: "customer-1", referralBy: "customer-2", referralCode: "fake",
  }));
  await assertFails(updateDoc(doc(customerDb, "customers/customer-1"), {
    walletAmount: "1000.00",
  }));
  await assertFails(updateDoc(doc(customerDb, "customers/customer-2"), {
    walletAmount: "1000.00",
  }));
  await assertFails(setDoc(doc(otherDb, "wallet_transaction/fake-referral"), {
    userId: "customer-2", amount: "1000.00", type: "referral",
  }));
});

test("wallet ledger reads are restricted to its owner", async () => {
  const ownerDb = environment.authenticatedContext("customer-1").firestore();
  const otherDb = environment.authenticatedContext("customer-2").firestore();
  assert.equal((await assertSucceeds(getDoc(doc(ownerDb, "wallet_transaction/ledger-1")))).exists(), true);
  await assertFails(getDoc(doc(otherDb, "wallet_transaction/ledger-1")));
});

test("bank details and withdrawals are private, with payout writes server-only", async () => {
  const ownerDb = environment.authenticatedContext("restaurant-owner").firestore();
  const driverDb = environment.authenticatedContext("driver-1").firestore();
  const otherDb = environment.authenticatedContext("customer-2").firestore();
  const walletAdminDb = environment.authenticatedContext("wallet-admin", {walletAdmin: true}).firestore();

  await assertSucceeds(getDoc(doc(ownerDb, "bank_details/owner-bank")));
  await assertSucceeds(getDoc(doc(driverDb, "bank_details/driver-bank")));
  await assertFails(getDoc(doc(ownerDb, "bank_details/driver-bank")));
  await assertFails(getDoc(doc(otherDb, "bank_details/owner-bank")));
  await assertSucceeds(getDoc(doc(walletAdminDb, "bank_details/owner-bank")));
  await assertSucceeds(getDocs(query(collection(ownerDb, "bank_details"), where("ownerId", "==", "restaurant-owner"))));
  await assertSucceeds(updateDoc(doc(ownerDb, "bank_details/owner-bank"), {accountNumber: "3333"}));
  await assertFails(updateDoc(doc(ownerDb, "bank_details/owner-bank"), {ownerId: "customer-2"}));
  await assertSucceeds(setDoc(doc(driverDb, "bank_details/driver-bank-new"), {
    id: "driver-bank-new", driverId: "driver-1", holderName: "Driver",
    accountNumber: "4444", bankName: "Test Bank",
  }));
  await assertFails(setDoc(doc(otherDb, "bank_details/forged"), {
    id: "forged", ownerId: "restaurant-owner", accountNumber: "5555",
  }));

  await assertSucceeds(getDoc(doc(ownerDb, "withdrawal_history/owner-withdrawal")));
  await assertSucceeds(getDoc(doc(driverDb, "withdrawal_history/driver-withdrawal")));
  await assertFails(getDoc(doc(ownerDb, "withdrawal_history/driver-withdrawal")));
  await assertFails(getDoc(doc(otherDb, "withdrawal_history/owner-withdrawal")));
  await assertSucceeds(getDoc(doc(walletAdminDb, "withdrawal_history/owner-withdrawal")));
  await assertSucceeds(getDocs(query(collection(driverDb, "withdrawal_history"), where("driverId", "==", "driver-1"))));
  await assertFails(setDoc(doc(ownerDb, "withdrawal_history/fake"), {
    id: "fake", ownerId: "restaurant-owner", amount: "999999.00", paymentStatus: "Pending",
  }));
  await assertFails(updateDoc(doc(walletAdminDb, "withdrawal_history/owner-withdrawal"), {
    paymentStatus: "Complete",
  }));
});

test("settings expose only explicitly public documents; payment settings stay server-only", async () => {
  const anonymousDb = environment.unauthenticatedContext().firestore();
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const ownerAdminDb = environment.authenticatedContext("owner-admin").firestore();

  await assertSucceeds(getDoc(doc(anonymousDb, "settings/help_support")));
  await assertSucceeds(getDoc(doc(customerDb, "settings/reward_setting")));
  await assertFails(getDoc(doc(anonymousDb, "settings/constant")));
  await assertFails(getDoc(doc(customerDb, "settings/smtp_settings")));
  await assertFails(getDoc(doc(ownerAdminDb, "settings/smtp_settings")));
  await assertFails(getDoc(doc(customerDb, "settings/ai_settings")));
  await assertFails(getDoc(doc(ownerAdminDb, "settings/ai_settings")));
  await assertFails(getDoc(doc(customerDb, "settings/payment")));
  await assertFails(getDoc(doc(ownerAdminDb, "settings/payment")));
  await assertFails(updateDoc(doc(ownerAdminDb, "settings/payment"), {providerStatus: "active"}));
  await assertFails(getDoc(doc(customerDb, "email_template/signup")));
});

test("landing page drafts stay private and only the owner-admin can publish", async () => {
  const anonymousDb = environment.unauthenticatedContext().firestore();
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const regularAdminDb = environment.authenticatedContext("admin-1").firestore();
  const ownerAdminDb = environment.authenticatedContext("owner-admin").firestore();
  const publicDoc = doc(anonymousDb, "settings/landing_page");
  const customerDoc = doc(customerDb, "settings/landing_page");
  const regularAdminDoc = doc(regularAdminDb, "settings/landing_page");
  const ownerAdminDoc = doc(ownerAdminDb, "settings/landing_page");

  await assertFails(getDoc(publicDoc));
  await assertFails(getDoc(customerDoc));
  await assertFails(getDoc(regularAdminDoc));
  await assertSucceeds(getDoc(ownerAdminDoc));
  await assertFails(updateDoc(customerDoc, {isPublished: true}));
  await assertFails(updateDoc(regularAdminDoc, {isPublished: true}));
  await assertSucceeds(updateDoc(ownerAdminDoc, {isPublished: true}));
  await assertSucceeds(getDoc(publicDoc));
  await assertSucceeds(updateDoc(ownerAdminDoc, {isPublished: false}));
  await assertFails(getDoc(publicDoc));
});

test("notifications are readable and updateable only by their recipient", async () => {
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const otherDb = environment.authenticatedContext("customer-2").firestore();
  const ownerDb = environment.authenticatedContext("restaurant-owner").firestore();

  await assertSucceeds(getDoc(doc(customerDb, "notification/customer-notice")));
  await assertFails(getDoc(doc(otherDb, "notification/customer-notice")));
  await assertSucceeds(getDoc(doc(ownerDb, "notification/owner-notice")));
  await assertFails(updateDoc(doc(otherDb, "notification/customer-notice"), {
    isRead: true,
  }));
  await assertSucceeds(updateDoc(doc(customerDb, "notification/customer-notice"), {
    isRead: true,
  }));
  await assertFails(updateDoc(doc(customerDb, "notification/customer-notice"), {
    title: "Tampered",
  }));
  await assertSucceeds(deleteDoc(doc(customerDb, "notification/customer-notice")));
});

test("customers can submit reviews only for their own orders", async () => {
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const otherDb = environment.authenticatedContext("customer-2").firestore();

  await assertSucceeds(setDoc(doc(customerDb, "review_customer/order-1"), {
    customerId: "customer-1",
    orderId: "order-1",
    rating: "5",
    type: "restaurant",
    vendorId: "vendor-1",
  }));
  await assertFails(setDoc(doc(otherDb, "review_customer/forged-review"), {
    customerId: "customer-2",
    orderId: "order-1",
    rating: "5",
    type: "restaurant",
  }));
});

test("support messages are limited to the ticket owner and active support employees", async () => {
  const customerDb = environment.authenticatedContext("customer-1").firestore();
  const otherDb = environment.authenticatedContext("customer-2").firestore();
  const supportDb = environment.authenticatedContext("support-agent").firestore();
  const customerMessage = doc(customerDb, "help_support_chat/ticket-1/chats/customer-message");
  await assertSucceeds(setDoc(customerMessage, {
    message: "I need assistance.",
    senderId: "customer-1",
    type: "text",
  }));
  await assertFails(getDoc(doc(otherDb, "help_support_chat/ticket-1/chats/customer-message")));
  await assertSucceeds(getDoc(doc(supportDb, "help_support_chat/ticket-1/chats/customer-message")));
  await assertSucceeds(setDoc(doc(supportDb, "help_support_chat/ticket-1/chats/support-message"), {
    message: "How can I help?",
    senderId: "support-agent",
    type: "text",
  }));
  await assertFails(setDoc(doc(otherDb, "help_support_chat/ticket-1/chats/impersonated-message"), {
    message: "Private message",
    senderId: "customer-1",
    type: "text",
  }));
});
