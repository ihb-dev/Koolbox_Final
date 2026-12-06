import {getApps, initializeApp} from "firebase-admin/app";
import {getFirestore} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

if (getApps().length === 0) initializeApp();

const db = getFirestore();
const KOOLBOX_SUPER_ADMIN_ROLE_ID = "e6b30c67-8bcf-4971-aaf7-b5e23284b77b";

const STRING_LIMITS: Record<string, number> = {
  radius: 32,
  minimum_amount_deposit: 32,
  minimum_amount_withdraw: 32,
  minimumAmountToOrderAccept: 32,
  termsAndConditions: 100_000,
  aboutApp: 100_000,
  privacyPolicy: 100_000,
  customerAppColor: 32,
  restaurantAppColor: 32,
  driverAppColor: 32,
  customerAppMinVersion: 32,
  restaurantAppMinVersion: 32,
  driverAppMinVersion: 32,
  referral_Amount: 32,
  countryCode: 16,
  clientIdForGoogleLogin: 256,
  appName: 120,
  secondsForOrderCancel: 16,
};

const BOOLEAN_FIELDS = new Set([
  "isVendorDocumentVerification",
  "isDriverDocumentVerification",
  "isSelfDelivery",
  "isDeliveryCharge",
  "isSubscriptionEnable",
]);

const SAFE_SETTING_FIELDS = new Set([...Object.keys(STRING_LIMITS), ...BOOLEAN_FIELDS, "mapSettings"]);

/**
 * Public, allowlisted configuration for Restaurant and Driver apps. This is
 * intentionally not a raw read of settings/constant: service-account links,
 * payment credentials, SMTP credentials, and notification server keys are
 * never returned to a client.
 */
export function sanitizePublicPartnerSettings(
  source: Record<string, unknown>,
): Record<string, unknown> {
  const result: Record<string, unknown> = {};
  for (const [key, maxLength] of Object.entries(STRING_LIMITS)) {
    const value = source[key];
    result[key] = typeof value === "string" && value.length <= maxLength ? value : "";
  }
  for (const key of BOOLEAN_FIELDS) {
    result[key] = source[key] === true;
  }
  const mapSettings = isRecord(source.mapSettings) ? source.mapSettings : {};
  const mapType = mapSettings.mapType;
  result.mapSettings = {
    googleMapKey: typeof mapSettings.googleMapKey === "string" && mapSettings.googleMapKey.length <= 512
      ? mapSettings.googleMapKey
      : "",
    mapType: mapType === "OSM Map" ? "OSM Map" : "Google Map",
  };
  return result;
}

export function validateAdminSettingsPatch(value: unknown): Record<string, unknown> {
  if (!isRecord(value) || Object.keys(value).length === 0 || Object.keys(value).length > 40) {
    throw new Error("invalid-settings-patch");
  }
  const patch: Record<string, unknown> = {};
  for (const [key, raw] of Object.entries(value)) {
    if (!SAFE_SETTING_FIELDS.has(key)) throw new Error("unsupported-settings-field");
    if (key === "mapSettings") {
      if (!isRecord(raw)) throw new Error("invalid-map-settings");
      const mapPatch: Record<string, string> = {};
      for (const [mapKey, mapValue] of Object.entries(raw)) {
        if (mapKey === "mapType" && (mapValue === "Google Map" || mapValue === "OSM Map")) {
          mapPatch.mapType = mapValue;
        } else if (mapKey === "googleMapKey" && typeof mapValue === "string" && mapValue.length <= 512) {
          mapPatch.googleMapKey = mapValue;
        } else {
          throw new Error("invalid-map-settings");
        }
      }
      if (Object.keys(mapPatch).length === 0) throw new Error("invalid-map-settings");
      patch.mapSettings = mapPatch;
      continue;
    }
    if (BOOLEAN_FIELDS.has(key)) {
      if (raw === null) continue;
      if (typeof raw !== "boolean") throw new Error("invalid-settings-value");
      patch[key] = raw;
      continue;
    }
    const maxLength = STRING_LIMITS[key];
    if (typeof raw !== "string" || raw.length > maxLength || hasControlChars(raw)) {
      throw new Error("invalid-settings-value");
    }
    patch[key] = raw;
  }
  if (Object.keys(patch).length === 0) throw new Error("empty-settings-patch");
  return patch;
}

export const getPublicPartnerSettings = onCall(
  {enforceAppCheck: true, maxInstances: 5},
  async () => {
    const [snapshot, statusSnapshot] = await Promise.all([
      db.collection("settings").doc("constant").get(),
      db.collection("settings").doc("status").get(),
    ]);
    if (!snapshot.exists) {
      throw new HttpsError("failed-precondition", "Public app settings are not configured.");
    }
    return {
      ...sanitizePublicPartnerSettings(snapshot.data() ?? {}),
      status: sanitizePartnerStatus(statusSnapshot.data()?.status),
    };
  },
);

export const getAdminGeneralSettings = onCall(
  {enforceAppCheck: true, maxInstances: 3},
  async (request) => {
    await requireSettingsAdmin(request.auth?.uid ?? null, request.auth?.token ?? {});
    const snapshot = await db.collection("settings").doc("constant").get();
    if (!snapshot.exists) {
      throw new HttpsError("failed-precondition", "App settings are not configured.");
    }
    const publicSettings = sanitizePublicPartnerSettings(snapshot.data() ?? {});
    const webNotificationKey = snapshot.get("web_notification_key");
    return {
      ...publicSettings,
      // VAPID is a public browser key, not a service-account credential.
      webNotificationKey: typeof webNotificationKey === "string" && webNotificationKey.length <= 1024
        ? webNotificationKey
        : "",
    };
  },
);

export const updateAdminGeneralSettings = onCall(
  {enforceAppCheck: true, maxInstances: 3},
  async (request) => {
    await requireSettingsAdmin(request.auth?.uid ?? null, request.auth?.token ?? {});
    let patch: Record<string, unknown>;
    try {
      patch = validateAdminSettingsPatch(request.data?.patch);
    } catch {
      throw new HttpsError("invalid-argument", "The app settings update is invalid.");
    }
    await db.collection("settings").doc("constant").set(patch, {merge: true});
    return {updated: true};
  },
);

async function requireSettingsAdmin(
  uid: string | null,
  token: Record<string, unknown>,
): Promise<string> {
  if (!uid) throw new HttpsError("unauthenticated", "Sign in to manage app settings.");
  const admin = await db.collection("admin").doc(uid).get();
  const hasOwnerRole = admin.exists && admin.get("roleId") === KOOLBOX_SUPER_ADMIN_ROLE_ID;
  const hasSettingsClaim = token.settingsAdmin === true;
  if (!admin.exists || admin.get("isActive") !== true || (!hasOwnerRole && !hasSettingsClaim)) {
    throw new HttpsError("permission-denied", "An active settings administrator is required.");
  }
  return uid;
}

function sanitizePartnerStatus(value: unknown): Array<{name: string; flag: string}> {
  if (!Array.isArray(value)) return [];
  return value.slice(0, 200).flatMap((entry) => {
    if (!isRecord(entry)) return [];
    const name = entry.name;
    const flag = entry.flag;
    if (typeof name !== "string" || name.length > 100 ||
      typeof flag !== "string" || flag.length > 16) return [];
    return [{name, flag}];
  });
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

function hasControlChars(value: string): boolean {
  return /[\u0000-\u0008\u000B\u000C\u000E-\u001F]/.test(value);
}
