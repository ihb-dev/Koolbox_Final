export const MAX_AUTH_AGE_FOR_SENSITIVE_ACTION_MS = 5 * 60 * 1000;

/** Require a recently authenticated session for irreversible self-service actions. */
export function hasRecentAuthentication(
  authTime: unknown,
  nowMs = Date.now(),
): boolean {
  if (typeof authTime !== "number" || !Number.isFinite(authTime) ||
    !Number.isFinite(nowMs) || authTime <= 0) return false;
  const authTimeMs = authTime * 1000;
  return authTimeMs <= nowMs + 30_000 &&
    nowMs - authTimeMs <= MAX_AUTH_AGE_FOR_SENSITIVE_ACTION_MS;
}
