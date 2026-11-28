import {getApps, initializeApp} from "firebase-admin/app";
import {getFirestore} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

if (getApps().length === 0) initializeApp();

export function sanitizePublicCustomerSettings(
  source: Record<string, unknown>,
): Record<string, unknown> {
  const mapSettings = source.mapSettings;
  const publicMapSettings = mapSettings && typeof mapSettings === "object"
    ? mapSettings as Record<string, unknown>
    : {};

  return {
    radius: source.radius ?? "50",
    minimum_amount_deposit: source.minimum_amount_deposit ?? "100",
    minimum_amount_withdraw: source.minimum_amount_withdraw ?? "100",
    clientIdForGoogleLogin: source.clientIdForGoogleLogin ?? "",
    termsAndConditions: source.termsAndConditions ?? "",
    aboutApp: source.aboutApp ?? "",
    privacyPolicy: source.privacyPolicy ?? "",
    customerAppColor: source.customerAppColor ?? "",
    customerAppMinVersion: source.customerAppMinVersion ?? "",
    isSelfDelivery: source.isSelfDelivery ?? false,
    referral_Amount: source.referral_Amount ?? "",
    countryCode: source.countryCode ?? "",
    isDeliveryCharge: source.isDeliveryCharge ?? false,
    isSubscriptionEnable: source.isSubscriptionEnable ?? false,
    mapSettings: {
      googleMapKey: publicMapSettings.googleMapKey ?? "",
      mapType: publicMapSettings.mapType ?? "Google Map",
    },
  };
}

export const getPublicCustomerSettings = onCall(
  {enforceAppCheck: true},
  async () => {
    const snapshot = await getFirestore().collection("settings").doc("constant").get();
    if (!snapshot.exists) {
      throw new HttpsError("failed-precondition", "Public app settings are not configured.");
    }

    return sanitizePublicCustomerSettings(snapshot.data() ?? {});
  },
);
