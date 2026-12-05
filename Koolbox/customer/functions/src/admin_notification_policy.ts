export interface NotificationRecipient {
  userType: "user" | "restaurant" | "driver" | "employee";
  customerId?: string;
  ownerId?: string;
  driverId?: string;
  employeeId?: string;
}

export interface AdminNotificationRequest {
  token?: string;
  topic?: string;
  title: string;
  body: string;
  data: Record<string, string>;
  isNewOrder: boolean;
  saveNotification: boolean;
  notificationId?: string;
  recipient?: NotificationRecipient;
}

export class NotificationRequestValidationError extends Error {}

const ALLOWED_TOPICS = new Set([
  "koolbox-customer",
  "koolbox-driver",
  "koolbox-restaurant",
]);
const RESERVED_DATA_KEYS = new Set([
  "from",
  "message_type",
  "title",
  "body",
  "click_action",
]);

/**
 * Validates an admin push request before it reaches the Firebase Admin SDK.
 * No service-account material or provider credentials are accepted from the
 * client; only a recipient device token/topic and bounded display data.
 */
export function parseAdminNotificationRequest(value: unknown): AdminNotificationRequest {
  if (!isRecord(value)) throw new NotificationRequestValidationError("invalid-request");

  const title = boundedText(value.title, 120, true);
  const body = boundedText(value.body, 1000, true);
  const data = parseData(value.data ?? value.payload);
  const rawToken = boundedText(value.token, 4096, false);
  const topic = boundedText(value.topic, 64, false);
  const token = rawToken || undefined;
  const normalizedTopic = topic || undefined;

  if (token && normalizedTopic) throw new NotificationRequestValidationError("multiple-targets");
  if (normalizedTopic && !ALLOWED_TOPICS.has(normalizedTopic)) {
    throw new NotificationRequestValidationError("topic-not-allowed");
  }

  const saveNotification = value.saveNotification === true;
  if (value.saveNotification !== undefined && typeof value.saveNotification !== "boolean") {
    throw new NotificationRequestValidationError("invalid-save-option");
  }
  if (!token && !normalizedTopic && !saveNotification) {
    throw new NotificationRequestValidationError("missing-target");
  }
  if (normalizedTopic && saveNotification) {
    throw new NotificationRequestValidationError("topic-cannot-save-recipient-notice");
  }

  let notificationId: string | undefined;
  let recipient: NotificationRecipient | undefined;
  if (saveNotification) {
    notificationId = boundedText(value.notificationId, 128, true);
    if (!/^[A-Za-z0-9_-]{8,128}$/.test(notificationId)) {
      throw new NotificationRequestValidationError("invalid-notification-id");
    }
    recipient = parseRecipient(data);
  }

  const isNewOrder = value.isNewOrder === true || data.isNewOrder === "true";
  data.isNewOrder = isNewOrder ? "true" : "false";

  return {
    token,
    topic: normalizedTopic,
    title,
    body,
    data,
    isNewOrder,
    saveNotification,
    notificationId,
    recipient,
  };
}

function parseRecipient(data: Record<string, string>): NotificationRecipient {
  const userType = data.userType;
  const mapping: Record<string, {type: NotificationRecipient["userType"]; key: keyof NotificationRecipient}> = {
    user: {type: "user", key: "customerId"},
    customer: {type: "user", key: "customerId"},
    restaurant: {type: "restaurant", key: "ownerId"},
    owner: {type: "restaurant", key: "ownerId"},
    driver: {type: "driver", key: "driverId"},
    employee: {type: "employee", key: "employeeId"},
  };
  const recipientType = mapping[userType ?? ""];
  if (!recipientType) throw new NotificationRequestValidationError("invalid-recipient-type");
  const recipientId = data[recipientType.key as string];
  if (typeof recipientId !== "string" || recipientId.length < 1 || recipientId.length > 128) {
    throw new NotificationRequestValidationError("invalid-recipient-id");
  }

  return {
    userType: recipientType.type,
    ...(recipientType.key === "customerId" ? {customerId: recipientId} : {}),
    ...(recipientType.key === "ownerId" ? {ownerId: recipientId} : {}),
    ...(recipientType.key === "driverId" ? {driverId: recipientId} : {}),
    ...(recipientType.key === "employeeId" ? {employeeId: recipientId} : {}),
  };
}

function parseData(value: unknown): Record<string, string> {
  if (value === undefined || value === null) return {};
  if (!isRecord(value)) throw new NotificationRequestValidationError("invalid-data");
  const entries = Object.entries(value);
  if (entries.length > 20) throw new NotificationRequestValidationError("too-many-data-fields");

  const result: Record<string, string> = {};
  for (const [key, raw] of entries) {
    if (!/^[A-Za-z][A-Za-z0-9_]{0,39}$/.test(key) ||
      RESERVED_DATA_KEYS.has(key.toLowerCase()) ||
      key.toLowerCase().startsWith("google") ||
      key.toLowerCase().startsWith("gcm")) {
      throw new NotificationRequestValidationError("invalid-data-key");
    }
    if (typeof raw !== "string" && typeof raw !== "number" && typeof raw !== "boolean") {
      throw new NotificationRequestValidationError("invalid-data-value");
    }
    const text = String(raw);
    if (text.length > 500 || /[\u0000-\u0008\u000B\u000C\u000E-\u001F]/.test(text)) {
      throw new NotificationRequestValidationError("data-value-too-large");
    }
    result[key] = text;
  }
  return result;
}

function boundedText(value: unknown, maxLength: number, required: boolean): string {
  if (typeof value !== "string") {
    if (!required && value === undefined) return "";
    throw new NotificationRequestValidationError("invalid-text");
  }
  const text = value.trim();
  if (required && text.length === 0) throw new NotificationRequestValidationError("empty-text");
  if (text.length > maxLength || /[\u0000-\u0008\u000B\u000C\u000E-\u001F]/.test(text)) {
    throw new NotificationRequestValidationError("text-too-large");
  }
  return text;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}
