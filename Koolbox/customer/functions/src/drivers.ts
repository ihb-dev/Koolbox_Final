import {getApps, initializeApp} from "firebase-admin/app";
import {getAuth} from "firebase-admin/auth";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";
import {formatMinorAmount, parseBalanceMinor} from "./wallet/validation";

if (getApps().length === 0) initializeApp();

const db = getFirestore();

function hasDriverAdminRole(token: Record<string, unknown>): boolean {
  return token.orderAdmin === true;
}

export const deleteDriverAccount = onCall({enforceAppCheck: true}, async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to continue.");
  const requestedDriverId = request.data?.driverId;
  const driverId = typeof requestedDriverId === "string" && requestedDriverId.trim().length > 0
    ? requestedDriverId.trim()
    : request.auth.uid;
  if (driverId.length > 128) throw new HttpsError("invalid-argument", "Invalid driver ID.");

  const selfDeletion = driverId === request.auth.uid;
  const operator = hasDriverAdminRole(request.auth.token);
  const driverRef = db.collection("driver").doc(driverId);
  const pendingWithdrawals = db.collection("withdrawal_history")
    .where("driverId", "==", driverId)
    .where("paymentStatus", "==", "Pending")
    .limit(1);

  const outcome = await db.runTransaction(async (transaction) => {
    const [driver, pending] = await Promise.all([
      transaction.get(driverRef),
      transaction.get(pendingWithdrawals),
    ]);
    if (!driver.exists) throw new HttpsError("not-found", "Driver account was not found.");
    const data = driver.data() ?? {};

    let ownerCanDelete = false;
    const vendorId = data.vendorId;
    if (typeof vendorId === "string" && vendorId.length > 0) {
      const vendor = await transaction.get(db.collection("vendors").doc(vendorId));
      if (vendor.exists && vendor.get("ownerId") === request.auth!.uid) {
        const owner = await transaction.get(db.collection("owner").doc(request.auth!.uid));
        ownerCanDelete = owner.exists && owner.get("active") === true && owner.get("isVerified") === true;
      }
    }
    if (!selfDeletion && !operator && !ownerCanDelete) {
      throw new HttpsError("permission-denied", "You cannot manage this driver account.");
    }

    const activeOrderIds = Array.isArray(data.activeOrderIds) ? data.activeOrderIds : [];
    if (activeOrderIds.length > 0 || data.status === "busy") {
      throw new HttpsError("failed-precondition", "Finish or reject active orders before deleting this account.");
    }
    if (!pending.empty) {
      throw new HttpsError("failed-precondition", "Resolve pending withdrawals before deleting this account.");
    }

    let walletMinor: number;
    try {
      walletMinor = parseBalanceMinor(data.walletAmount ?? "0");
    } catch {
      throw new HttpsError("failed-precondition", "The driver wallet balance is invalid.");
    }
    if (walletMinor !== 0) {
      throw new HttpsError("failed-precondition", "Withdraw or resolve the driver wallet balance before deleting this account.");
    }

    const deletedAt = FieldValue.serverTimestamp();
    if (selfDeletion) {
      transaction.update(driverRef, {
        active: false,
        isVerified: false,
        isOnline: false,
        status: "deleted",
        activeOrderIds: [],
        firstName: "",
        lastName: "",
        email: "",
        countryCode: "",
        phoneNumber: "",
        profileImage: "",
        fcmToken: "",
        slug: "",
        searchEmailKeywords: [],
        searchNameKeywords: [],
        location: FieldValue.delete(),
        position: FieldValue.delete(),
        accountDeletedAt: deletedAt,
      });
    } else {
      transaction.update(driverRef, {
        active: false,
        isOnline: false,
        status: "free",
        activeOrderIds: [],
        vendorId: FieldValue.delete(),
        accountRemovedAt: deletedAt,
        walletAmount: formatMinorAmount(walletMinor),
      });
    }
    return {selfDeletion};
  });

  if (outcome.selfDeletion) {
    try {
      await getAuth().deleteUser(driverId);
    } catch (error) {
      try {
        await getAuth().updateUser(driverId, {disabled: true});
      } catch {
        // The Firestore account is already scrubbed and disabled from app access.
      }
      throw new HttpsError("internal", "The driver profile was removed, but authentication cleanup needs administrator attention.");
    }
  }
  return {success: true, deleted: outcome.selfDeletion};
});
