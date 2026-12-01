import * as assert from "node:assert/strict";
import {after, before, test} from "node:test";

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import {
  doc,
  deleteDoc,
  getDoc,
  runTransaction,
  setDoc,
  updateDoc,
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
    await setDoc(doc(firestore, "admin/admin-1"), {
      id: "admin-1", isActive: true, roleId: "admin-role",
    });
    await setDoc(doc(firestore, "admin/inactive-admin"), {
      id: "inactive-admin", isActive: false, roleId: "admin-role",
    });
    await setDoc(doc(firestore, "role_permissions/admin-role"), {name: "admin"});
    await setDoc(doc(firestore, "role_permissions/other-role"), {name: "other"});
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
    await setDoc(doc(firestore, "settings/smtp_settings"), {
      password: "smtp-password",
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

test("admin login can read only the caller's account and active assigned role", async () => {
  const adminDb = environment.authenticatedContext("admin-1").firestore();
  const inactiveDb = environment.authenticatedContext("inactive-admin").firestore();
  const strangerDb = environment.authenticatedContext("customer-1").firestore();
  const anonymousDb = environment.unauthenticatedContext().firestore();

  await assertSucceeds(getDoc(doc(adminDb, "admin/admin-1")));
  await assertSucceeds(getDoc(doc(adminDb, "role_permissions/admin-role")));
  await assertFails(getDoc(doc(adminDb, "admin/inactive-admin")));
  await assertFails(getDoc(doc(adminDb, "role_permissions/other-role")));
  await assertFails(getDoc(doc(inactiveDb, "role_permissions/admin-role")));
  await assertFails(getDoc(doc(strangerDb, "admin/admin-1")));
  await assertFails(getDoc(doc(strangerDb, "role_permissions/admin-role")));
  await assertFails(getDoc(doc(anonymousDb, "admin/admin-1")));
  await assertFails(setDoc(doc(strangerDb, "admin/customer-1"), {
    isActive: true, roleId: "admin-role",
  }));
  await assertFails(updateDoc(doc(adminDb, "admin/admin-1"), {roleId: "other-role"}));
  await assertFails(updateDoc(doc(adminDb, "role_permissions/admin-role"), {name: "changed"}));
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
});

test("product owners cannot reassign a product to another vendor", async () => {
  const ownerDb = environment.authenticatedContext("restaurant-owner").firestore();
  const otherDb = environment.authenticatedContext("other-owner").firestore();
  const product = doc(ownerDb, "product/product-1");

  await assertSucceeds(updateDoc(product, {productName: "Updated product"}));
  await assertFails(updateDoc(product, {vendorId: "vendor-2"}));
  await assertFails(updateDoc(doc(otherDb, "product/product-1"), {
    productName: "Unauthorized update",
  }));
  await assertFails(deleteDoc(doc(otherDb, "product/product-1")));
  await assertFails(setDoc(doc(otherDb, "product/forged-product"), {
    vendorId: "vendor-1", productName: "Forged",
  }));
  await assertSucceeds(setDoc(doc(ownerDb, "product/own-product"), {
    vendorId: "vendor-1", productName: "Owned",
  }));
  await assertSucceeds(deleteDoc(doc(ownerDb, "product/own-product")));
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
  await assertFails(setDoc(doc(firestore, "wallet_transaction/fake-ledger"), {
    userId: "customer-1",
    amount: "1000.00",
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

  await assertSucceeds(getDoc(doc(customerDb, "orders/order-1")));
  await assertFails(getDoc(doc(otherCustomerDb, "orders/order-1")));
  await assertSucceeds(getDoc(doc(driverDb, "orders/order-1")));
  await assertSucceeds(getDoc(doc(restaurantDb, "orders/order-1")));
  await assertSucceeds(getDoc(doc(operatorDb, "orders/order-1")));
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

test("settings expose only explicitly public documents", async () => {
  const anonymousDb = environment.unauthenticatedContext().firestore();
  const customerDb = environment.authenticatedContext("customer-1").firestore();

  await assertSucceeds(getDoc(doc(anonymousDb, "settings/help_support")));
  await assertSucceeds(getDoc(doc(customerDb, "settings/reward_setting")));
  await assertFails(getDoc(doc(anonymousDb, "settings/constant")));
  await assertFails(getDoc(doc(customerDb, "settings/smtp_settings")));
  await assertFails(getDoc(doc(customerDb, "email_template/signup")));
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
