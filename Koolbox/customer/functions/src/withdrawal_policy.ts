import {parseBalanceMinor} from "./wallet/validation";

/** Parse a major-unit amount submitted by an owner or driver into minor units. */
export function parseWithdrawalAmountMinor(value: unknown): number {
  if (typeof value !== "string" && typeof value !== "number") {
    throw new Error("invalid-withdrawal-amount");
  }
  if (typeof value === "string" && value.trim().length === 0) {
    throw new Error("invalid-withdrawal-amount");
  }
  let amountMinor: number;
  try {
    amountMinor = parseBalanceMinor(value);
  } catch {
    throw new Error("invalid-withdrawal-amount");
  }
  if (amountMinor <= 0) throw new Error("invalid-withdrawal-amount");
  return amountMinor;
}

export function parseMinimumWithdrawalMinor(value: unknown): number {
  if (value === undefined || value === null || value === "") return 0;
  try {
    return parseBalanceMinor(value);
  } catch {
    throw new Error("invalid-withdrawal-minimum");
  }
}

export type WithdrawalTerminalStatus = "Complete" | "Rejected";

export function parseWithdrawalTerminalStatus(value: unknown): WithdrawalTerminalStatus {
  if (value === "Complete" || value === "Rejected") return value;
  throw new Error("invalid-withdrawal-status");
}
