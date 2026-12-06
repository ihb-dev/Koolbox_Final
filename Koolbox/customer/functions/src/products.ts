import {getApps, initializeApp} from "firebase-admin/app";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

import {decrementSubscriptionQuota} from "./subscription_quota";

if (getApps().length === 0) initializeApp();

const db = getFirestore();
const PRODUCT_FIELDS = [
  "categoryId",
  "categoryModel",
  "subCategoryId",
  "subCategoryModel",
  "foodType",
  "discountType",
  "maxQuantity",
  "inStock",
  "price",
  "discount",
  "description",
  "productImage",
  "addonsList",
  "variationList",
  "itemTag",
  "searchKeywords",
  "preparationTime",
  "taxes",
] as const;

function text(value: unknown, maxLength: number): string {
  return typeof value === "string" ? value.trim().slice(0, maxLength) : "";
}

function copyJsonValue(value: unknown, depth = 0): unknown {
  if (depth > 6) throw new HttpsError("invalid-argument", "Product data is too deeply nested.");
  if (value === null || typeof value === "boolean") return value;
  if (typeof value === "string") return value.slice(0, 10_000);
  if (typeof value === "number") {
    if (!Number.isFinite(value)) throw new HttpsError("invalid-argument", "Product data contains an invalid number.");
    return value;
  }
  if (Array.isArray(value)) {
    if (value.length > 100) throw new HttpsError("invalid-argument", "Product lists are too large.");
    return value.map((item) => copyJsonValue(item, depth + 1));
  }
  if (typeof value === "object") {
    const entries = Object.entries(value as Record<string, unknown>);
    if (entries.length > 100) throw new HttpsError("invalid-argument", "Product data contains too many fields.");
    return Object.fromEntries(entries.map(([key, item]) => [key.slice(0, 100), copyJsonValue(item, depth + 1)]));
  }
  throw new HttpsError("invalid-argument", "Product data contains an unsupported value.");
}

function productDataFromRequest(input: unknown, productId: string, vendorId: string): Record<string, unknown> {
  if (!input || typeof input !== "object" || Array.isArray(input)) {
    throw new HttpsError("invalid-argument", "Product details are required.");
  }
  const source = input as Record<string, unknown>;
  const productName = text(source.productName, 160);
  const price = text(source.price, 32);
  if (!productName || !price || !Number.isFinite(Number(price)) || Number(price) < 0) {
    throw new HttpsError("invalid-argument", "A product name and valid price are required.");
  }

  const product: Record<string, unknown> = {
    id: productId,
    vendorId,
    productName,
    price,
    reviewSum: "0.0",
    reviewCount: "0.0",
    likedUser: [],
    createAt: FieldValue.serverTimestamp(),
  };
  for (const key of PRODUCT_FIELDS) {
    if (Object.prototype.hasOwnProperty.call(source, key)) {
      product[key] = copyJsonValue(source[key]);
    }
  }
  if (typeof product.inStock !== "boolean") product.inStock = true;
  if (typeof product.description === "string") product.description = product.description.slice(0, 5000);
  if (typeof product.productImage === "string") product.productImage = product.productImage.slice(0, 2048);
  if (typeof product.searchKeywords !== "undefined" && !Array.isArray(product.searchKeywords)) {
    throw new HttpsError("invalid-argument", "Product search keywords are invalid.");
  }
  if (Buffer.byteLength(JSON.stringify(product), "utf8") > 800_000) {
    throw new HttpsError("invalid-argument", "Product data is too large.");
  }
  return product;
}

export const createRestaurantProduct = onCall(
  {enforceAppCheck: true, maxInstances: 20},
  async (request) => {
    if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to add a menu item.");
    const productInput = request.data?.product;
    if (!productInput || typeof productInput !== "object" || Array.isArray(productInput)) {
      throw new HttpsError("invalid-argument", "Product details are required.");
    }
    const raw = productInput as Record<string, unknown>;
    const productId = text(raw.id, 128);
    const vendorId = text(raw.vendorId, 128);
    if (!productId || !vendorId || productId.includes("/") || vendorId.includes("/")) {
      throw new HttpsError("invalid-argument", "Product and restaurant IDs are required.");
    }
    const product = productDataFromRequest(raw, productId, vendorId);

    const productRef = db.collection("product").doc(productId);
    const vendorRef = db.collection("vendors").doc(vendorId);
    const ownerRef = db.collection("owner").doc(request.auth.uid);
    const settingsRef = db.collection("settings").doc("constant");

    const result = await db.runTransaction(async (transaction) => {
      const [existing, vendor, owner, settings] = await Promise.all([
        transaction.get(productRef),
        transaction.get(vendorRef),
        transaction.get(ownerRef),
        transaction.get(settingsRef),
      ]);
      if (existing.exists) throw new HttpsError("already-exists", "This product already exists.");
      if (!vendor.exists || vendor.get("ownerId") !== request.auth!.uid) {
        throw new HttpsError("permission-denied", "Only the restaurant owner can add products.");
      }
      if (!owner.exists || owner.get("active") !== true || owner.get("isVerified") !== true ||
        (typeof owner.get("vendorId") === "string" && owner.get("vendorId") !== vendorId)) {
        throw new HttpsError("permission-denied", "An active verified restaurant account is required.");
      }

      let remainingProducts: string | null;
      try {
        remainingProducts = decrementSubscriptionQuota(
          settings.get("isSubscriptionEnable"),
          owner.get("subscriptionPlanId"),
          owner.get("remainingProducts"),
          {expiresAt: owner.get("subscriptionExpiryDate")},
        );
      } catch (error) {
        const code = error instanceof Error ? error.message : "invalid-subscription-quota";
        if (code === "subscription-quota-exhausted") {
          throw new HttpsError("failed-precondition", "The restaurant has used all products included in its subscription.");
        }
        if (code === "subscription-expired" || code === "subscription-plan-required") {
          throw new HttpsError("failed-precondition", "An active restaurant subscription is required to add products.");
        }
        throw new HttpsError("failed-precondition", "Restaurant product quota is invalid.");
      }

      transaction.create(productRef, product);
      if (remainingProducts !== null) {
        transaction.update(ownerRef, {remainingProducts});
      }
      return {productId, remainingProducts};
    });

    return {created: true, ...result};
  },
);
