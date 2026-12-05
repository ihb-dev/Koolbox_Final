import {createHash} from "node:crypto";

import {getApps, initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {logger} from "firebase-functions";
import {HttpsError, onCall} from "firebase-functions/v2/https";

import {
  formatMinorAmount,
  MAX_DAILY_TRANSFER_MINOR,
  MAX_TRANSFER_MINOR,
  parseBalanceMinor,
  requireCustomerId,
  requireIdempotencyKey,
  requirePositiveMinorAmount,
  requireReason,
} from "./validation";

if (getApps().length === 0) initializeApp();

const db = getFirestore();
const MAX_ADMIN_CREDIT_MINOR = 5_000_000;

function failFromValidation(error: unknown): never {
  const code = error instanceof Error ? error.message : "invalid-argument";
  if (code === "invalid-amount" || code === "invalid-recipient" ||
    code === "invalid-idempotency-key" || code === "invalid-reason") {
    throw new HttpsError("invalid-argument", code);
  }
  throw error;
}

function accountBalanceMinor(
  data: FirebaseFirestore.DocumentData | undefined,
  accountType: "user" | "owner" | "driver" = "user",
): number {
  if (!data) throw new HttpsError("not-found", "Wallet account was not found.");
  if (data.isActive === false || (accountType !== "user" && data.active === false)) {
    throw new HttpsError("permission-denied", "Wallet account is inactive.");
  }
  try {
    return parseBalanceMinor(data.walletAmount ?? "0");
  } catch {
    throw new HttpsError("failed-precondition", "Wallet balance is invalid; contact support.");
  }
}

function notificationId(operationId: string, userId: string): string {
  return createHash("sha256").update(`${operationId}:${userId}`).digest("hex");
}

async function notifyWalletUsers(notifications: Array<{
  id: string;
  userId: string;
  title: string;
  body: string;
  type: string;
  operationId: string;
  recipientType?: "user" | "owner" | "driver";
}>): Promise<void> {
  await Promise.all(notifications.map(async (notice) => {
    try {
      const recipientType = notice.recipientType ?? "user";
      const collection = recipientType === "user" ? "customers" : recipientType;
      const userType = recipientType === "owner" ? "restaurant" : recipientType;
      const user = await db.collection(collection).doc(notice.userId).get();
      const token = user.get("fcmToken");
      if (typeof token !== "string" || token.length === 0) return;

      await getMessaging().send({
        token,
        notification: {title: notice.title, body: notice.body},
        data: {
          type: notice.type,
          transactionId: notice.operationId,
          userType,
        },
      });
    } catch (error) {
      logger.warn("Wallet operation notification failed.", {
        notificationId: notice.id,
        error: error instanceof Error ? error.message : String(error),
      });
    }
  }));
}

export const transferWallet = onCall({enforceAppCheck: true}, async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to transfer wallet funds.");

  let recipientId: string;
  let operationId: string;
  let amountMinor: number;
  try {
    recipientId = requireCustomerId(request.data?.recipientId, request.auth.uid);
    operationId = requireIdempotencyKey(request.data?.idempotencyKey);
    amountMinor = requirePositiveMinorAmount(request.data?.amountMinor, MAX_TRANSFER_MINOR);
  } catch (error) {
    failFromValidation(error);
  }

  const senderId = request.auth.uid;
  const now = new Date();
  const day = now.toISOString().slice(0, 10);
  const senderRef = db.collection("customers").doc(senderId);
  const recipientRef = db.collection("customers").doc(recipientId);
  const operationRef = db.collection("wallet_operations").doc(operationId);
  const dailyRef = db.collection("wallet_transfer_limits").doc(`${senderId}_${day}`);
  const senderLedgerRef = db.collection("wallet_transaction").doc(`${operationId}_debit`);
  const recipientLedgerRef = db.collection("wallet_transaction").doc(`${operationId}_credit`);
  const senderNoticeId = notificationId(operationId, senderId);
  const recipientNoticeId = notificationId(operationId, recipientId);
  const senderNoticeRef = db.collection("notification").doc(senderNoticeId);
  const recipientNoticeRef = db.collection("notification").doc(recipientNoticeId);

  const outcome = await db.runTransaction(async (transaction) => {
    const [existing, sender, recipient, daily] = await Promise.all([
      transaction.get(operationRef),
      transaction.get(senderRef),
      transaction.get(recipientRef),
      transaction.get(dailyRef),
    ]);

    if (existing.exists) {
      if (existing.get("initiatorId") !== senderId || existing.get("kind") !== "transfer") {
        throw new HttpsError("already-exists", "Idempotency key has already been used.");
      }
      if (existing.get("recipientId") !== recipientId ||
        existing.get("amountMinor") !== amountMinor) {
        throw new HttpsError("already-exists", "Idempotency key was reused with different transfer details.");
      }
      return {duplicate: true, notifications: []};
    }

    const senderBalance = accountBalanceMinor(sender.data());
    const recipientBalance = accountBalanceMinor(recipient.data());
    if (senderBalance < amountMinor) {
      throw new HttpsError("failed-precondition", "Insufficient wallet balance.");
    }

    const amountTransferredToday = Number(daily.get("amountMinor") ?? 0);
    if (!Number.isSafeInteger(amountTransferredToday) || amountTransferredToday < 0 ||
      amountTransferredToday + amountMinor > MAX_DAILY_TRANSFER_MINOR) {
      throw new HttpsError("resource-exhausted", "Daily wallet transfer limit exceeded.");
    }

    const senderNext = senderBalance - amountMinor;
    const recipientNext = recipientBalance + amountMinor;
    if (!Number.isSafeInteger(recipientNext)) {
      throw new HttpsError("failed-precondition", "Recipient wallet balance is too large.");
    }

    const senderName = `${sender.get("firstName") ?? ""} ${sender.get("lastName") ?? ""}`.trim();
    const recipientName = `${recipient.get("firstName") ?? ""} ${recipient.get("lastName") ?? ""}`.trim();
    const amount = formatMinorAmount(amountMinor);

    transaction.update(senderRef, {walletAmount: formatMinorAmount(senderNext)});
    transaction.update(recipientRef, {walletAmount: formatMinorAmount(recipientNext)});
    transaction.set(dailyRef, {
      userId: senderId,
      day,
      amountMinor: amountTransferredToday + amountMinor,
      updatedAt: FieldValue.serverTimestamp(),
    });
    transaction.create(operationRef, {
      id: operationId,
      kind: "transfer",
      initiatorId: senderId,
      senderId,
      recipientId,
      amountMinor,
      amount,
      createdAt: FieldValue.serverTimestamp(),
    });
    transaction.create(senderLedgerRef, {
      id: `${operationId}_debit`,
      transactionId: operationId,
      userId: senderId,
      relatedUserId: recipientId,
      relatedUserName: recipientName,
      amount,
      amountMinor,
      isCredit: false,
      type: "user",
      paymentType: "wallet_transfer",
      note: `Wallet transfer to ${recipientName || "customer"}`,
      createdDate: FieldValue.serverTimestamp(),
      balanceAfterMinor: senderNext,
    });
    transaction.create(recipientLedgerRef, {
      id: `${operationId}_credit`,
      transactionId: operationId,
      userId: recipientId,
      relatedUserId: senderId,
      relatedUserName: senderName,
      amount,
      amountMinor,
      isCredit: true,
      type: "user",
      paymentType: "wallet_transfer",
      note: `Wallet transfer from ${senderName || "customer"}`,
      createdDate: FieldValue.serverTimestamp(),
      balanceAfterMinor: recipientNext,
    });

    for (const [noticeRef, userId, title, body] of [
      [senderNoticeRef, senderId, "Wallet transfer sent", `You sent ${amount}.`],
      [recipientNoticeRef, recipientId, "Wallet transfer received", `You received ${amount}.`],
    ] as const) {
      transaction.create(noticeRef, {
        id: noticeRef.id,
        type: "wallet",
        userType: "user",
        customerId: userId,
        senderId,
        title,
        description: body,
        isRead: false,
        transactionId: operationId,
        createdAt: FieldValue.serverTimestamp(),
      });
    }

    return {
      duplicate: false,
      notifications: [
        {id: senderNoticeId, userId: senderId, title: "Wallet transfer sent", body: `You sent ${amount}.`, type: "wallet", operationId},
        {id: recipientNoticeId, userId: recipientId, title: "Wallet transfer received", body: `You received ${amount}.`, type: "wallet", operationId},
      ],
    };
  });

  if (!outcome.duplicate) await notifyWalletUsers(outcome.notifications);
  return {transactionId: operationId, duplicate: outcome.duplicate};
});

export const adminCreditWallet = onCall({enforceAppCheck: true}, async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to continue.");
  if (request.auth.token.walletAdmin !== true) {
    throw new HttpsError("permission-denied", "Wallet administrator permission is required.");
  }

  const rawRecipientType = request.data?.recipientType ?? "user";
  if (rawRecipientType !== "user" && rawRecipientType !== "owner" && rawRecipientType !== "driver") {
    throw new HttpsError("invalid-argument", "Unsupported wallet account type.");
  }
  const recipientType = rawRecipientType as "user" | "owner" | "driver";
  let recipientId: string;
  let operationId: string;
  let amountMinor: number;
  try {
    const value = request.data?.recipientId;
    if (typeof value !== "string" || value.length < 1 || value.length > 128) {
      throw new Error("invalid-recipient");
    }
    recipientId = value;
    operationId = requireIdempotencyKey(request.data?.idempotencyKey);
    amountMinor = requirePositiveMinorAmount(request.data?.amountMinor, MAX_ADMIN_CREDIT_MINOR);
  } catch (error) {
    failFromValidation(error);
  }

  let reason: string;
  try {
    reason = requireReason(request.data?.reason);
  } catch (error) {
    failFromValidation(error);
  }

  const adminId = request.auth.uid;
  const recipientCollection = recipientType === "user" ? "customers" : recipientType;
  const recipientRef = db.collection(recipientCollection).doc(recipientId);
  const operationRef = db.collection("wallet_operations").doc(operationId);
  const ledgerRef = db.collection("wallet_transaction").doc(`${operationId}_credit`);
  const noticeId = notificationId(operationId, recipientId);
  const noticeRef = db.collection("notification").doc(noticeId);

  const outcome = await db.runTransaction(async (transaction) => {
    const [existing, recipient] = await Promise.all([
      transaction.get(operationRef),
      transaction.get(recipientRef),
    ]);
    if (existing.exists) {
      if (existing.get("initiatorId") !== adminId || existing.get("kind") !== "admin_credit") {
        throw new HttpsError("already-exists", "Idempotency key has already been used.");
      }
      if (existing.get("recipientId") !== recipientId ||
        existing.get("recipientType") !== recipientType ||
        existing.get("amountMinor") !== amountMinor ||
        existing.get("reason") !== reason) {
        throw new HttpsError("already-exists", "Idempotency key was reused with different credit details.");
      }
      return {duplicate: true};
    }

    const currentBalance = accountBalanceMinor(recipient.data(), recipientType);
    const nextBalance = currentBalance + amountMinor;
    if (!Number.isSafeInteger(nextBalance)) {
      throw new HttpsError("failed-precondition", "Wallet balance is too large.");
    }
    const amount = formatMinorAmount(amountMinor);

    transaction.update(recipientRef, {walletAmount: formatMinorAmount(nextBalance)});
    transaction.create(operationRef, {
      id: operationId,
      kind: "admin_credit",
      initiatorId: adminId,
      administratorId: adminId,
      recipientId,
      recipientType,
      amountMinor,
      amount,
      reason,
      createdAt: FieldValue.serverTimestamp(),
    });
    transaction.create(ledgerRef, {
      id: `${operationId}_credit`,
      transactionId: operationId,
      userId: recipientId,
      amount,
      amountMinor,
      isCredit: true,
      type: recipientType,
      paymentType: "admin_credit",
      note: reason,
      administratorId: adminId,
      reason,
      createdDate: FieldValue.serverTimestamp(),
      balanceAfterMinor: nextBalance,
    });
    const recipientField = recipientType === "user" ? "customerId" : `${recipientType}Id`;
    const notificationUserType = recipientType === "owner" ? "restaurant" : recipientType;
    transaction.create(noticeRef, {
      id: noticeId,
      [recipientField]: recipientId,
      senderId: adminId,
      title: "Wallet Top-Up Successful",
      description: `${amount} has been added to your wallet by the Admin.`,
      type: "wallet-topup",
      userType: notificationUserType,
      orderId: operationId,
      transactionId: operationId,
      isRead: false,
      createdAt: FieldValue.serverTimestamp(),
    });
    return {duplicate: false};
  });

  if (!outcome.duplicate) {
    await notifyWalletUsers([{
      id: operationId,
      userId: recipientId,
      title: "Wallet credited",
      body: `Your wallet was credited ${formatMinorAmount(amountMinor)}.`,
      type: "wallet-topup",
      operationId,
      recipientType,
    }]);
  }
  return {transactionId: operationId, duplicate: outcome.duplicate};
});
