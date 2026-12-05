/**
 * Validate a subscription entitlement and return the remaining quota after one
 * successful operation. `null` means subscription limits are disabled or the
 * active plan is explicitly unlimited (-1).
 */
export function decrementSubscriptionQuota(
  enabled: unknown,
  subscriptionPlanId: unknown,
  currentQuota: unknown,
  options: {expiresAt?: unknown; now?: Date} = {},
): string | null {
  if (enabled === false) return null;
  if (enabled !== true) throw new Error("invalid-subscription-setting");
  if (typeof subscriptionPlanId !== "string" || subscriptionPlanId.trim().length === 0) {
    throw new Error("subscription-plan-required");
  }

  const expiry = parseExpiryDate(options.expiresAt);
  const now = options.now ?? new Date();
  if (!Number.isFinite(now.getTime())) throw new Error("invalid-subscription-clock");
  if (expiry !== null && expiry.getTime() < now.getTime()) {
    throw new Error("subscription-expired");
  }

  if (currentQuota === null || currentQuota === undefined || currentQuota === "") {
    throw new Error("invalid-subscription-quota");
  }
  const quotaText = typeof currentQuota === "string" ? currentQuota.trim() : String(currentQuota);
  if (quotaText === "-1") return null;
  if (!/^\d+$/.test(quotaText)) throw new Error("invalid-subscription-quota");
  const remaining = Number(quotaText);
  if (!Number.isSafeInteger(remaining)) throw new Error("invalid-subscription-quota");
  if (remaining === 0) throw new Error("subscription-quota-exhausted");
  return String(remaining - 1);
}

function parseExpiryDate(value: unknown): Date | null {
  if (value === null || value === undefined) return null;
  if (value instanceof Date) {
    if (!Number.isFinite(value.getTime())) throw new Error("invalid-subscription-expiry");
    return value;
  }
  if (typeof value === "object" && value !== null &&
    "toDate" in value && typeof value.toDate === "function") {
    const date = value.toDate();
    if (date instanceof Date && Number.isFinite(date.getTime())) return date;
  }
  throw new Error("invalid-subscription-expiry");
}
