import * as assert from "node:assert/strict";
import {test} from "node:test";

import {
  NotificationRequestValidationError,
  parseAdminNotificationRequest,
} from "./admin_notification_policy";

const validTokenRequest = {
  token: "device-token-value",
  title: "Order update",
  body: "Your order is being prepared.",
  payload: {type: "order", orderId: "order-1", userType: "user"},
};

test("admin notification input is bounded and normalized for FCM", () => {
  const parsed = parseAdminNotificationRequest(validTokenRequest);
  assert.equal(parsed.title, "Order update");
  assert.equal(parsed.data.orderId, "order-1");
  assert.equal(parsed.data.isNewOrder, "false");
  assert.equal(parsed.token, "device-token-value");
  assert.equal(parsed.topic, undefined);
});

test("in-app notices require a valid recipient and stable request id", () => {
  const parsed = parseAdminNotificationRequest({
    ...validTokenRequest,
    saveNotification: true,
    notificationId: "notification-request-001",
    payload: {userType: "driver", driverId: "driver-1", type: "order"},
  });
  assert.equal(parsed.recipient?.userType, "driver");
  assert.equal(parsed.recipient?.driverId, "driver-1");

  assert.throws(() => parseAdminNotificationRequest({
    ...validTokenRequest,
    saveNotification: true,
    notificationId: "notification-request-001",
    payload: {userType: "driver", customerId: "customer-1"},
  }), NotificationRequestValidationError);
});

test("topic broadcasts are restricted to explicit app audiences", () => {
  assert.equal(parseAdminNotificationRequest({
    topic: "koolbox-driver",
    title: "Service notice",
    body: "A short maintenance window is scheduled.",
  }).topic, "koolbox-driver");

  assert.throws(() => parseAdminNotificationRequest({
    topic: "all-users",
    title: "Service notice",
    body: "A short maintenance window is scheduled.",
  }), NotificationRequestValidationError);
});

test("requests reject ambiguous targets, invalid data keys, and oversized text", () => {
  assert.throws(() => parseAdminNotificationRequest({
    ...validTokenRequest,
    topic: "koolbox-driver",
  }), NotificationRequestValidationError);
  assert.throws(() => parseAdminNotificationRequest({
    ...validTokenRequest,
    payload: {googleFoo: "blocked"},
  }), NotificationRequestValidationError);
  assert.throws(() => parseAdminNotificationRequest({
    ...validTokenRequest,
    title: "x".repeat(121),
  }), NotificationRequestValidationError);
});

test("a notice cannot be saved to an arbitrary topic", () => {
  assert.throws(() => parseAdminNotificationRequest({
    topic: "koolbox-customer",
    title: "Notice",
    body: "Message",
    saveNotification: true,
    notificationId: "notification-request-002",
  }), NotificationRequestValidationError);
});
