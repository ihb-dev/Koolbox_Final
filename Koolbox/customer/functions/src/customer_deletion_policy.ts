import {parseBalanceMinor} from "./wallet/validation";

export const ACTIVE_CUSTOMER_ORDER_STATUSES = [
  "pending",
  "preparing",
  "on_the_way",
  "order_pending",
  "order_accepted",
  "order_on_ready",
  "driver_assigned",
  "driver_accepted",
  "driver_rejected",
  "driver_picked",
] as const;

/** Returns the safe, user-facing reason an account cannot yet be deleted. */
export function customerDeletionBlocker(
  walletAmount: unknown,
  orderStatuses: readonly unknown[],
): string | null {
  let walletMinor: number;
  try {
    walletMinor = parseBalanceMinor(walletAmount ?? "0");
  } catch {
    return "The wallet balance could not be verified. Contact support before deleting the account.";
  }
  if (walletMinor !== 0) {
    return "Use or resolve the remaining wallet balance before deleting the account.";
  }
  if (orderStatuses.some((status) => ACTIVE_CUSTOMER_ORDER_STATUSES.includes(status as typeof ACTIVE_CUSTOMER_ORDER_STATUSES[number]))) {
    return "Finish or resolve active orders before deleting the account.";
  }
  return null;
}
