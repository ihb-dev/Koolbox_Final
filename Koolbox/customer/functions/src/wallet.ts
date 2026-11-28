import * as admin from "firebase-admin";
import * as functions from "firebase-functions";
import * as * as db from "firebase-admin/firestore";
import * as * as auth from "firebase-admin/auth";

admin.initializeApp();

// Firestore reference
const db = admin.firestore();
const auth = admin.auth();

// ============================================================
// transferWallet - Server-authorized wallet transfer
// Migrated from legacy WalletService.transitionOrder / transferWallet
// Must validate:
// - Sender has sufficient balance
// - Receiver exists
// - Amount is positive
// - Server-side ledger update (atomic operation)
// Do not trust client-supplied balances or amounts.
// ============================================================

export const transferWallet = async (senderUid: string, receiverUid: string, amount: number): Promise<{ success: boolean; message: string; newBalance?: string }> => {
  if (amount <= 0) {
    return { success: false, message: "Amount must be positive" };
  }

  // Get sender and receiver documents
  const senderRef = db.collection("customers").doc(senderUid);
  const receiverRef = db.collection("customers").doc(receiverUid);

  const senderDoc = await senderRef.get();
  const receiverDoc = await receiverRef.get();

  if (!senderDoc.exists) {
    return { success: false, message: "Sender not found" };
  }
  if (!receiverDoc.exists) {
    return { success: false, message: "Receiver not found" };
  }

  const senderData = senderDoc.data()!;
  const receiverData = receiverDoc.data()!;

  let senderBalance = 0;
  if (senderData.walletAmount !== undefined) {
    senderBalance = parseFloat(senderData.walletAmount as string);
  }

  if (senderBalance < amount) {
    return { success: false, message: "Insufficient wallet balance" };
  }

  // Atomic update using Firestore transaction
  return await db.runTransaction(async (t) => {
    const senderNewSnapshot = await t.get(senderRef);
    const senderNewData = senderNewSnapshot.data();
    const senderNewBalance = senderNewData?.walletAmount 
      ? parseFloat(senderNewData.walletAmount as string) - amount 
      : -amount;

    const receiverNewSnapshot = await t.get(receiverRef);
    const receiverNewData = receiverNewSnapshot.data();
    const receiverNewBalance = receiverNewData?.walletAmount 
      ? parseFloat(receiverNewData.walletAmount as string) + amount 
      : amount;

    // Update sender
    t.update(senderRef, { walletAmount: senderNewBalance.toFixed(2) });

    // Update receiver
    t.update(receiverRef, { walletAmount: receiverNewBalance.toFixed(2) });

    return {
      success: true,
      message: "Wallet transfer completed",
      newBalance: receiverNewBalance.toFixed(2)
    };
  });
};

// ============================================================
// adminCreditWallet - Server-authorized admin wallet credit
// Migrated from legacy adminCreditWallet
// Only active admins can credit wallets.
// Credits must be traceable and auditable.
// ============================================================

export const adminCreditWallet = async (adminUid: string, targetUid: string, amount: number, reason: string): Promise<{ success: boolean; message: string; newBalance?: string }> => {
  if (amount <= 0) {
    return { success: false, message: "Amount must be positive" };
  }

  // Verify admin
  const adminRef = db.collection("admin").doc(adminUid);
  const adminDoc = await adminRef.get();

  if (!adminDoc.exists) {
    return { success: false, message: "Admin not found" };
  }

  const adminData = adminDoc.data()!;
  if (!adminData.isActive) {
    return { success: false, message: "Admin account is not active" };
  }

  // Get target customer
  const targetRef = db.collection("customers").doc(targetUid);
  const targetDoc = await targetRef.get();

  if (!targetDoc.exists) {
    return { success: false, message: "Target customer not found" };
  }

  const targetData = targetDoc.data()!;

  // Atomic update using Firestore transaction
  return await db.runTransaction(async (t) => {
    const targetNewSnapshot = await t.get(targetRef);
    const targetNewData = targetNewSnapshot.data();
    const targetNewBalance = targetNewData?.walletAmount 
      ? parseFloat(targetNewData.walletAmount as string) + amount 
      : amount;

    // Update customer wallet
    t.update(targetRef, { walletAmount: targetNewBalance.toFixed(2) });

    // TODO: Log this credit operation for audit trail
    // Could write to a wallet_transaction collection

    return {
      success: true,
      message: `Wallet credited: ${reason}`,
      newBalance: targetNewBalance.toFixed(2)
    };
  });
};