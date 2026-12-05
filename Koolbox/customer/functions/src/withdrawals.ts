import {createHash} from "node:crypto";

import {getApps, initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

import {formatMinorAmount, parseBalanceMinor, requireIdempotencyKey} from "./wallet/validation";
import {
  parseMinimumWithdrawalMinor,
  parseWithdrawalAmountMinor,
  parseWithdrawalTerminalStatus,
} from "./withdrawal_policy";

if (getApps().length === 0) initializeApp();

const db = getFirestore();
const MAX_NOTE_LENGTH = 500;
const MAX_BANK_FIELD_LENGTH = 200;

function cleanText(value: unknown, maxLength = MAX_BANK_FIELD_LENGTH): string {
  if (typeof value !== "string") return "";
  return value.trim().slice(0, maxLength);
}

function validationError(error: unknown): never {
  const code = error instanceof Error ? error.message : "invalid-argument";
  if (code === "invalid-idempotency-key" || code === "invalid-withdrawal-amount" ||
    code === "invalid-withdrawal-status") {
    throw new HttpsError("invalid-argument", code);
  }
  if (code === "invalid-withdrawal-minimum") {
    throw new HttpsError("failed-precondition", "Withdrawal minimum is not configured correctly.");
  }
  throw error;
}

function amountFingerprint(input: {
  accountId: string;
  type: string;
  amountMinor: number;
  bankDetailId: string;
  note: string;
}): string {
  return createHash("sha256").update(JSON.stringify(input)).digest("hex");
}

function operationDocumentId(uid: string, idempotencyKey: string): string {
  return createHash("sha256").update(`${uid}:${idempotencyKey}`).digest("hex");
}

export const requestWithdrawal = onCall(
  {enforceAppCheck: true, maxInstances: 20},
  async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to request a withdrawal.");

    let idempotencyKey: string;
    let amountMinor: number;
    try {
      idempotencyKey = requireIdempotencyKey(request.data?.idempotencyKey);
      amountMinor = parseWithdrawalAmountMinor(request.data?.amount);
    } catch (error) {
      validationError(error);
    }

    const uid = request.auth.uid;
    const type = request.data?.type;
    if (type !== "restaurant" && type !== "driver") {
      throw new HttpsError("invalid-argument", "Unsupported withdrawal account type.");
    }
    const note = cleanText(request.data?.note, MAX_NOTE_LENGTH);
    if (note.length === 0) {
      throw new HttpsError("invalid-argument", "A withdrawal note is required.");
    }
    const bankDetailId = request.data?.bankDetailId;
    if (typeof bankDetailId !== "string" || bankDetailId.length < 1 || bankDetailId.length > 128 || bankDetailId.includes("/")) {
      throw new HttpsError("invalid-argument", "A saved bank account is required.");
    }

    const accountCollection = type === "restaurant" ? "owner" : "driver";
    const accountRef = db.collection(accountCollection).doc(uid);
    const bankRef = db.collection("bank_details").doc(bankDetailId);
    const settingsRef = db.collection("settings").doc("constant");
    const withdrawalRef = db.collection("withdrawal_history").doc(idempotencyKey);
    const operationId = operationDocumentId(uid, idempotencyKey);
    const operationRef = db.collection("withdrawal_operations").doc(operationId);
    const ledgerRef = db.collection("wallet_transaction").doc(`${operationId}_debit`);
    const notificationId = createHash("sha256").update(`${operationId}:requester`).digest("hex");
    const notificationRef = db.collection("notification").doc(notificationId);
    const pendingRequestsQuery = db.collection("withdrawal_history")
      .where(type === "restaurant" ? "ownerId" : "driverId", "==", uid)
      .where("paymentStatus", "==", "Pending")
      .limit(1);
    const fingerprint = amountFingerprint({accountId: uid, type, amountMinor, bankDetailId, note});

    const outcome = await db.runTransaction(async (transaction) => {
      const [existing, collision, account, bank, settings, pendingRequests] = await Promise.all([
        transaction.get(operationRef),
        transaction.get(withdrawalRef),
        transaction.get(accountRef),
        transaction.get(bankRef),
        transaction.get(settingsRef),
        transaction.get(pendingRequestsQuery),
      ]);

      if (existing.exists) {
        if (existing.get("accountId") !== uid || existing.get("fingerprint") !== fingerprint) {
          throw new HttpsError("already-exists", "Idempotency key was reused with different withdrawal details.");
        }
        return {duplicate: true, withdrawalId: existing.get("withdrawalId") as string};
      }
      if (collision.exists) {
        throw new HttpsError("already-exists", "Withdrawal request ID is already in use.");
      }
      if (!pendingRequests.empty) {
        throw new HttpsError("failed-precondition", "You already have a pending withdrawal request.");
      }
      if (!account.exists || account.get("userType") !== (type === "restaurant" ? "owner" : "driver")) {
        throw new HttpsError("permission-denied", "A matching owner or driver account is required.");
      }
      if (!bank.exists || bank.get(type === "restaurant" ? "ownerId" : "driverId") !== uid) {
        throw new HttpsError("permission-denied", "The selected bank account does not belong to you.");
      }

      const bankDetails: Record<string, string> = {
        id: bankDetailId,
        holderName: cleanText(bank.get("holderName")),
        accountNumber: cleanText(bank.get("accountNumber")),
        swiftCode: cleanText(bank.get("swiftCode")),
        ifscCode: cleanText(bank.get("ifscCode")),
        bankName: cleanText(bank.get("bankName")),
        branchCity: cleanText(bank.get("branchCity")),
        branchCountry: cleanText(bank.get("branchCountry")),
      };
      bankDetails[type === "restaurant" ? "ownerId" : "driverId"] = uid;
      if (!bankDetails.holderName || !bankDetails.accountNumber || !bankDetails.bankName) {
        throw new HttpsError("failed-precondition", "The selected bank account details are incomplete.");
      }

      let minimumMinor: number;
      let balanceMinor: number;
      try {
        minimumMinor = parseMinimumWithdrawalMinor(settings.get("minimum_amount_withdraw") ?? "100");
        balanceMinor = parseBalanceMinor(account.get("walletAmount") ?? "0");
      } catch {
        throw new HttpsError("failed-precondition", "Wallet or withdrawal settings are invalid.");
      }
      if (amountMinor < minimumMinor) {
        throw new HttpsError("failed-precondition", "Withdrawal amount is below the configured minimum.");
      }
      if (amountMinor > balanceMinor) {
        throw new HttpsError("failed-precondition", "Insufficient wallet balance.");
      }

      const amount = formatMinorAmount(amountMinor);
      const balanceAfterMinor = balanceMinor - amountMinor;
      const withdrawalId = idempotencyKey;
      transaction.update(accountRef, {walletAmount: formatMinorAmount(balanceAfterMinor)});
      transaction.create(withdrawalRef, {
        id: withdrawalId,
        ownerId: type === "restaurant" ? uid : null,
        driverId: type === "driver" ? uid : null,
        note,
        paymentStatus: "Pending",
        adminNote: null,
        amount,
        amountMinor,
        type,
        paymentId: null,
        createdDate: FieldValue.serverTimestamp(),
        paymentDate: null,
        bank_details: bankDetails,
      });
      transaction.create(operationRef, {
        id: operationId,
        idempotencyKey,
        accountId: uid,
        accountType: type,
        withdrawalId,
        amountMinor,
        bankDetailId,
        fingerprint,
        createdAt: FieldValue.serverTimestamp(),
      });
      transaction.create(ledgerRef, {
        id: ledgerRef.id,
        transactionId: withdrawalId,
        userId: uid,
        amount,
        amountMinor,
        isCredit: false,
        type,
        paymentType: "wallet_withdrawal",
        note: "Withdrawal request submitted",
        createdDate: FieldValue.serverTimestamp(),
        balanceAfterMinor,
      });
      transaction.create(notificationRef, {
        id: notificationId,
        type: "wallet",
        userType: type,
        ...(type === "restaurant" ? {ownerId: uid} : {driverId: uid}),
        senderId: uid,
        title: "Withdrawal request submitted",
        description: `Your withdrawal request for ${amount} is pending review.`,
        isRead: false,
        transactionId: withdrawalId,
        createdAt: FieldValue.serverTimestamp(),
      });

      return {duplicate: false, withdrawalId};
    });

    return {accepted: true, ...outcome};
  },
);

export const updateWithdrawalStatus = onCall(
  {enforceAppCheck: true, maxInstances: 10},
  async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to update a payout request.");
    if (request.auth.token.walletAdmin !== true) {
      throw new HttpsError("permission-denied", "Wallet administrator permission is required.");
    }

    const withdrawalId = request.data?.withdrawalId;
    if (typeof withdrawalId !== "string" || !/^[A-Za-z0-9_-]{20,64}$/.test(withdrawalId)) {
      throw new HttpsError("invalid-argument", "A valid withdrawal request ID is required.");
    }
    let status: "Complete" | "Rejected";
    try {
      status = parseWithdrawalTerminalStatus(request.data?.paymentStatus);
    } catch (error) {
      validationError(error);
    }
    const adminNote = cleanText(request.data?.adminNote, MAX_NOTE_LENGTH);
    const paymentId = cleanText(request.data?.paymentId, 128);
    if (status === "Rejected" && adminNote.length === 0) {
      throw new HttpsError("invalid-argument", "A reason is required when rejecting a withdrawal.");
    }

    const withdrawalRef = db.collection("withdrawal_history").doc(withdrawalId);
    const outcome = await db.runTransaction(async (transaction) => {
      const withdrawal = await transaction.get(withdrawalRef);
      if (!withdrawal.exists) throw new HttpsError("not-found", "Withdrawal request was not found.");
      if (withdrawal.get("paymentStatus") === status) return {duplicate: true};
      if (withdrawal.get("paymentStatus") !== "Pending") {
        throw new HttpsError("failed-precondition", "Only pending withdrawal requests can be finalized.");
      }

      const type = withdrawal.get("type");
      const accountId = type === "restaurant" ? withdrawal.get("ownerId") : type === "driver" ? withdrawal.get("driverId") : null;
      if (typeof accountId !== "string" || accountId.length === 0) {
        throw new HttpsError("failed-precondition", "Withdrawal account is invalid.");
      }
      const amountMinor = withdrawal.get("amountMinor");
      if (!Number.isSafeInteger(amountMinor) || amountMinor <= 0) {
        throw new HttpsError("failed-precondition", "Withdrawal amount is invalid.");
      }
      const accountCollection = type === "restaurant" ? "owner" : "driver";
      const accountRef = db.collection(accountCollection).doc(accountId);
      const account = await transaction.get(accountRef);
      if (!account.exists) throw new HttpsError("not-found", "Withdrawal account was not found.");

      if (status === "Rejected") {
        let balanceMinor: number;
        try {
          balanceMinor = parseBalanceMinor(account.get("walletAmount") ?? "0");
        } catch {
          throw new HttpsError("failed-precondition", "Wallet balance is invalid.");
        }
        const balanceAfterMinor = balanceMinor + amountMinor;
        if (!Number.isSafeInteger(balanceAfterMinor)) {
          throw new HttpsError("failed-precondition", "Wallet balance is too large.");
        }
        transaction.update(accountRef, {walletAmount: formatMinorAmount(balanceAfterMinor)});
        const refundOperationId = createHash("sha256").update(`withdrawal-refund:${withdrawalId}`).digest("hex");
        transaction.create(db.collection("wallet_transaction").doc(`${refundOperationId}_credit`), {
          id: `${refundOperationId}_credit`,
          transactionId: withdrawalId,
          userId: accountId,
          amount: formatMinorAmount(amountMinor),
          amountMinor,
          isCredit: true,
          type,
          paymentType: "wallet_withdrawal_refund",
          note: `Refund for rejected withdrawal ${withdrawalId}`,
          createdDate: FieldValue.serverTimestamp(),
          balanceAfterMinor,
        });
      }

      transaction.update(withdrawalRef, {
        paymentStatus: status,
        adminNote: adminNote || null,
        paymentId: paymentId || null,
        paymentDate: FieldValue.serverTimestamp(),
        statusUpdatedBy: request.auth!.uid,
        statusUpdatedAt: FieldValue.serverTimestamp(),
      });
      return {duplicate: false};
    });

    return {updated: true, ...outcome};
  },
);
