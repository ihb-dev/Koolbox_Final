import {getApps, initializeApp} from "firebase-admin/app";
import {getAuth} from "firebase-admin/auth";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import type {DocumentReference, Query} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

import {hasRecentAuthentication} from "./auth_guard";
import {ACTIVE_CUSTOMER_ORDER_STATUSES, customerDeletionBlocker} from "./customer_deletion_policy";

if (getApps().length === 0) initializeApp();

const db = getFirestore();

async function deleteMatching(query: Query): Promise<void> {
  const pageSize = 400;
  let page = await query.limit(pageSize).get();
  while (!page.empty) {
    const batch = db.batch();
    for (const document of page.docs) batch.delete(document.ref);
    await batch.commit();
    if (page.size < pageSize) return;
    page = await query.startAfter(page.docs[page.docs.length - 1]).limit(pageSize).get();
  }
}

async function deleteCustomerPrivateRecords(uid: string): Promise<void> {
  const supportChats = new Map<string, DocumentReference>();
  const supportSnapshots = await Promise.all([
    db.collection("help_support_chat").where("userId", "==", uid).get(),
    db.collection("help_support_chat").where("customerId", "==", uid).get(),
  ]);
  for (const snapshot of supportSnapshots) {
    for (const document of snapshot.docs) supportChats.set(document.id, document.ref);
  }

  await Promise.all([
    deleteMatching(db.collection("notification").where("customerId", "==", uid)),
    deleteMatching(db.collection("mail").where("ownerId", "==", uid)),
    deleteMatching(db.collection("email_delivery_requests").where("ownerId", "==", uid)),
    db.collection("referral").doc(uid).delete(),
    ...[...supportChats.values()].map((reference) => db.recursiveDelete(reference)),
  ]);
}

export const deleteCustomerAccount = onCall({enforceAppCheck: true}, async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to delete your account.");
  if (!hasRecentAuthentication(request.auth.token.auth_time)) {
    throw new HttpsError("failed-precondition", "Sign in again before deleting your account.");
  }

  const uid = request.auth.uid;
  const customerRef = db.collection("customers").doc(uid);
  const activeOrders = db.collection("orders")
    .where("customerId", "==", uid)
    .where("orderStatus", "in", [...ACTIVE_CUSTOMER_ORDER_STATUSES])
    .limit(1);

  await db.runTransaction(async (transaction) => {
    const [customer, orders] = await Promise.all([
      transaction.get(customerRef),
      transaction.get(activeOrders),
    ]);
    const blocker = customerDeletionBlocker(
      customer.exists ? customer.get("walletAmount") : "0",
      orders.docs.map((order) => order.get("orderStatus")),
    );
    if (blocker) throw new HttpsError("failed-precondition", blocker);

    if (customer.exists) {
      transaction.update(customerRef, {
        isActive: false,
        accountDeletionPending: true,
        accountDeletionRequestedAt: FieldValue.serverTimestamp(),
      });
    }
  });

  // Clear private records before removing the profile and Auth identity. The
  // profile is already marked inactive, so retries cannot place new orders.
  try {
    await deleteCustomerPrivateRecords(uid);
    await customerRef.delete();
  } catch {
    throw new HttpsError("internal", "Your account data could not be fully removed. Please retry or contact support.");
  }

  try {
    await getAuth().deleteUser(uid);
  } catch (error) {
    if (error !== null && typeof error === "object" && "code" in error &&
      error.code === "auth/user-not-found") {
      return {success: true};
    }
    try {
      await getAuth().updateUser(uid, {disabled: true});
    } catch {
      // Do not restore the removed profile if Auth cleanup also fails.
    }
    throw new HttpsError("internal", "Your profile was removed, but sign-in cleanup needs administrator attention.");
  }

  return {success: true};
});
