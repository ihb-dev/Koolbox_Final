export const MAX_TRANSFER_MINOR = 50_000;
export const MAX_DAILY_TRANSFER_MINOR = 200_000;

const IDEMPOTENCY_KEY_PATTERN = /^[A-Za-z0-9_-]{20,64}$/;

export function requireIdempotencyKey(value: unknown): string {
  if (typeof value !== "string" || !IDEMPOTENCY_KEY_PATTERN.test(value)) {
    throw new Error("invalid-idempotency-key");
  }
  return value;
}

export function requirePositiveMinorAmount(value: unknown, maximum: number): number {
  if (!Number.isSafeInteger(value) || (value as number) < 1 || (value as number) > maximum) {
    throw new Error("invalid-amount");
  }
  return value as number;
}

export function requireCustomerId(value: unknown, callerId: string): string {
  if (typeof value !== "string" || value.length < 1 || value.length > 128 || value === callerId) {
    throw new Error("invalid-recipient");
  }
  return value;
}

export function requireReason(value: unknown): string {
  if (typeof value !== "string" || value.trim().length < 5 || value.trim().length > 500) {
    throw new Error("invalid-reason");
  }
  return value.trim();
}

export function parseBalanceMinor(value: unknown): number {
  if (typeof value !== "string" && typeof value !== "number") {
    throw new Error("invalid-wallet-balance");
  }

  const parsed = Number(value);
  if (!Number.isFinite(parsed) || parsed < 0 || !Number.isSafeInteger(Math.round(parsed * 100))) {
    throw new Error("invalid-wallet-balance");
  }

  const minor = Math.round(parsed * 100);
  if (Math.abs(parsed * 100 - minor) > 0.000001) {
    throw new Error("invalid-wallet-balance");
  }
  return minor;
}

export function formatMinorAmount(amountMinor: number): string {
  return (amountMinor / 100).toFixed(2);
}
