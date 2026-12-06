import {getApps, initializeApp} from "firebase-admin/app";
import {getAuth} from "firebase-admin/auth";
import {FieldValue, getFirestore} from "firebase-admin/firestore";
import {HttpsError, onCall} from "firebase-functions/v2/https";

if (getApps().length === 0) initializeApp();

const db = getFirestore();
type Data = Record<string, unknown>;

function isRecord(value: unknown): value is Data {
  return value !== null && typeof value === "object" && !Array.isArray(value);
}

export function hasDriverAdminRole(token: Data): boolean {
  return token.orderAdmin === true;
}

function boundedString(source: Data, field: string, maximum: number): string | undefined {
  if (!(field in source)) return undefined;
  const value = source[field];
  if (value == null) return "";
  if (typeof value !== "string" || value.trim().length > maximum) {
    throw new HttpsError("invalid-argument", `Invalid driver ${field}.`);
  }
  return value.trim();
}

function stringArray(source: Data, field: string, maximum: number, itemLength: number): string[] | undefined {
  if (!(field in source)) return undefined;
  const value = source[field];
  if (!Array.isArray(value) || value.length > maximum || value.some((item) =>
    typeof item !== "string" || item.trim().length === 0 || item.trim().length > itemLength)) {
    throw new HttpsError("invalid-argument", `Invalid driver ${field}.`);
  }
  return [...new Set(value.map((item) => (item as string).trim()))];
}

export function normalizeDocuments(value: unknown): Array<Data> {
  if (!Array.isArray(value) || value.length > 30) {
    throw new HttpsError("invalid-argument", "Invalid driver verification documents.");
  }
  return value.map((raw) => {
    if (!isRecord(raw) || typeof raw.documentId !== "string" || raw.documentId.trim().length === 0 || raw.documentId.trim().length > 128 ||
      !Array.isArray(raw.documentImage) || raw.documentImage.length > 5 ||
      raw.documentImage.some((image) => typeof image !== "string" || image.length > 2048) ||
      (raw.isVerify !== undefined && typeof raw.isVerify !== "boolean") ||
      (raw.isTwoSide !== undefined && typeof raw.isTwoSide !== "boolean")) {
      throw new HttpsError("invalid-argument", "Invalid driver verification document data.");
    }
    return {
      documentId: raw.documentId.trim(),
      documentImage: raw.documentImage,
      isVerify: raw.isVerify === true,
      isTwoSide: raw.isTwoSide === true,
    };
  });
}

function normalizeVehicle(value: unknown, verified: boolean): Data {
  if (!isRecord(value)) throw new HttpsError("invalid-argument", "Driver vehicle details are required.");
  const read = (field: string, max: number) => {
    const item = value[field];
    if (item == null) return "";
    if (typeof item !== "string" || item.trim().length > max) {
      throw new HttpsError("invalid-argument", `Invalid vehicle ${field}.`);
    }
    return item.trim();
  };
  const normalized: Data = {
    vehicleTypeName: read("vehicleTypeName", 64),
    modelName: read("modelName", 128),
    vehicleNumber: read("vehicleNumber", 64),
    isVerified: verified,
  };
  if ("vehicleImage" in value) normalized.vehicleImage = read("vehicleImage", 2048);
  return normalized;
}

export function profilePatch(profile: Data): Data {
  const patch: Data = {};
  for (const [field, maximum] of [
    ["firstName", 100],
    ["lastName", 100],
    ["slug", 160],
    ["countryCode", 16],
    ["phoneNumber", 32],
    ["profileImage", 2048],
    ["fcmToken", 4096],
  ] as const) {
    const value = boundedString(profile, field, maximum);
    if (value !== undefined) patch[field] = value;
  }
  const names = stringArray(profile, "searchNameKeywords", 200, 160);
  const emails = stringArray(profile, "searchEmailKeywords", 200, 254);
  const zones = stringArray(profile, "zoneIds", 100, 128);
  if (names !== undefined) patch.searchNameKeywords = names;
  if (emails !== undefined) patch.searchEmailKeywords = emails;
  if (zones !== undefined) patch.zoneIds = zones;

  if ("verifyDocument" in profile) patch.verifyDocument = normalizeDocuments(profile.verifyDocument);
  if ("driverVehicleDetails" in profile) {
    // Verification is computed by the function after combining this patch with
    // the current document list; the client-provided flag is never trusted.
    patch.driverVehicleDetails = normalizeVehicle(profile.driverVehicleDetails, false);
  }
  return patch;
}

/** Driver coverage zones are platform-admin-managed, never self- or restaurant-managed. */
export function enforceDriverZoneAssignmentPolicy(
  patch: Data,
  profile: Data,
  existing: Data | undefined,
  operator: boolean,
): void {
  if (operator || !Object.prototype.hasOwnProperty.call(profile, "zoneIds")) return;

  const requested = Array.isArray(patch.zoneIds) ? patch.zoneIds as string[] : [];
  const current = Array.isArray(existing?.zoneIds)
    ? existing.zoneIds.filter((zone): zone is string => typeof zone === "string")
    : [];
  const normalizedRequested = [...new Set(requested)].sort();
  const normalizedCurrent = [...new Set(current)].sort();
  if (normalizedRequested.length > 0 && !existing) {
    throw new HttpsError("permission-denied", "Only a platform administrator can assign driver zones.");
  }
  if (normalizedRequested.some((zone, index) => zone !== normalizedCurrent[index]) ||
    normalizedRequested.length !== normalizedCurrent.length) {
    throw new HttpsError("permission-denied", "Only a platform administrator can change driver zones.");
  }
  // Full-model saves from restaurant clients may include the currently assigned
  // list. Do not write it back; only the operator path can mutate this field.
  delete patch.zoneIds;
}

function sameDocumentEvidence(current: unknown, requested: unknown): boolean {
  if (!Array.isArray(current) || !Array.isArray(requested) || current.length !== requested.length) return false;
  return current.every((raw, index) => {
    const previous = isRecord(raw) ? raw : {};
    const next = isRecord(requested[index]) ? requested[index] as Data : {};
    return previous.documentId === next.documentId &&
      JSON.stringify(previous.documentImage) === JSON.stringify(next.documentImage) &&
      (previous.isTwoSide === true) === (next.isTwoSide === true);
  });
}

export function verifiedFrom(
  profile: Data,
  existing: Data | undefined,
  requiresDocumentVerification: boolean,
  requestedVehicleVerified?: boolean,
): boolean {
  if (!requiresDocumentVerification) return true;
  const vehicle = isRecord(profile.driverVehicleDetails)
    ? profile.driverVehicleDetails
    : isRecord(existing?.driverVehicleDetails) ? existing.driverVehicleDetails : {};
  const vehicleVerified = requestedVehicleVerified ?? vehicle.isVerified === true;
  const vehicleReady = ["vehicleTypeName", "modelName", "vehicleNumber"]
    .every((field) => typeof vehicle[field] === "string" && (vehicle[field] as string).trim().length > 0);
  const documents = Array.isArray(profile.verifyDocument)
    ? profile.verifyDocument
    : Array.isArray(existing?.verifyDocument) ? existing.verifyDocument : [];
  const documentsVerified = documents.length > 0 && documents.every((document) =>
    isRecord(document) && typeof document.documentId === "string" && document.documentId.trim().length > 0 &&
    document.isVerify === true && Array.isArray(document.documentImage) &&
    document.documentImage.length > 0 && document.documentImage.every((image) => typeof image === "string" && image.length > 0));
  return vehicleVerified && vehicleReady && documentsVerified;
}

export const manageDriverAccount = onCall({enforceAppCheck: true}, async (request) => {
  if (!request.auth) throw new HttpsError("unauthenticated", "Sign in to continue.");
  const driverId = request.data?.driverId;
  const profile = request.data?.profile;
  if (typeof driverId !== "string" || driverId.trim().length === 0 || driverId.length > 128 ||
    !isRecord(profile)) {
    throw new HttpsError("invalid-argument", "Invalid driver profile.");
  }
  const uid = driverId.trim();
  const self = uid === request.auth.uid;
  const operator = hasDriverAdminRole(request.auth.token);
  const requestedVendorId = boundedString(profile, "vendorId", 128);
  const requestedVehicle = profile.driverVehicleDetails;
  let requestedVehicleVerified: boolean | undefined;
  if (isRecord(requestedVehicle) && "isVerified" in requestedVehicle) {
    if (typeof requestedVehicle.isVerified !== "boolean") {
      throw new HttpsError("invalid-argument", "Invalid vehicle verification state.");
    }
    requestedVehicleVerified = requestedVehicle.isVerified;
  }
  const patch = profilePatch(profile);

  if (!self && !operator && !requestedVendorId) {
    throw new HttpsError("permission-denied", "Only an authorized operator or restaurant owner can manage this driver.");
  }

  let authUser;
  try {
    authUser = await getAuth().getUser(uid);
  } catch {
    throw new HttpsError("not-found", "The driver authentication account was not found.");
  }
  if (authUser.disabled) throw new HttpsError("failed-precondition", "The driver authentication account is disabled.");
  if (authUser.email && typeof profile.email === "string" && profile.email.trim().toLowerCase() !== authUser.email.toLowerCase()) {
    throw new HttpsError("permission-denied", "Driver email must match its authentication account.");
  }

  const driverRef = db.collection("driver").doc(uid);
  return db.runTransaction(async (transaction) => {
    const [current, settings] = await Promise.all([
      transaction.get(driverRef),
      transaction.get(db.collection("settings").doc("constant")),
    ]);
    const existing = current.exists ? current.data() ?? {} : undefined;
    const requiresDocumentVerification = settings.get("isDriverDocumentVerification") !== false;
    enforceDriverZoneAssignmentPolicy(patch, profile, existing, operator);
    if (!self && !operator) delete patch.verifyDocument;

    if (self && existing) {
      const selfEditableFields = new Set(["verifyDocument", "driverVehicleDetails"]);
      if (Object.keys(profile).some((field) => !selfEditableFields.has(field))) {
        throw new HttpsError("permission-denied", "Drivers may only submit their own verification documents and vehicle details.");
      }

      const submittedDocuments = Array.isArray(patch.verifyDocument)
        ? patch.verifyDocument as Array<Data>
        : undefined;
      const documentsChanged = submittedDocuments !== undefined &&
        !sameDocumentEvidence(existing.verifyDocument, submittedDocuments);
      const submittedVehicle = isRecord(patch.driverVehicleDetails)
        ? patch.driverVehicleDetails
        : undefined;
      const previousVehicle = isRecord(existing.driverVehicleDetails) ? existing.driverVehicleDetails : {};
      const vehicleFields = ["vehicleTypeName", "modelName", "vehicleNumber"];
      if (isRecord(profile.driverVehicleDetails) && "vehicleImage" in profile.driverVehicleDetails) {
        vehicleFields.push("vehicleImage");
      }
      const vehicleChanged = submittedVehicle !== undefined && vehicleFields.some((field) =>
        previousVehicle[field] !== submittedVehicle[field]);

      if (Array.isArray(existing.activeOrderIds) && existing.activeOrderIds.length > 0 &&
        requiresDocumentVerification && (documentsChanged || vehicleChanged)) {
        throw new HttpsError("failed-precondition", "Finish active orders before changing verification documents or vehicle details.");
      }

      if (documentsChanged && submittedDocuments) {
        patch.verifyDocument = submittedDocuments.map((document) => ({
          ...document,
          isVerify: !requiresDocumentVerification,
        }));
      } else {
        delete patch.verifyDocument;
      }
      if (vehicleChanged && submittedVehicle) {
        patch.driverVehicleDetails = {
          ...previousVehicle,
          ...submittedVehicle,
          isVerified: !requiresDocumentVerification,
        };
      } else {
        delete patch.driverVehicleDetails;
      }

      if (documentsChanged || vehicleChanged) {
        if (requiresDocumentVerification) {
          patch.isVerified = false;
          patch.active = false;
          patch.isOnline = false;
        } else {
          patch.isVerified = true;
        }
        transaction.update(driverRef, patch);
      }
      return {success: true, created: false, reviewRequired: requiresDocumentVerification && (documentsChanged || vehicleChanged)};
    }

    if (!self && !operator && !requestedVendorId && !existing) {
      throw new HttpsError("permission-denied", "A vendor ID is required for this driver.");
    }

    let vendorId = typeof existing?.vendorId === "string" ? existing.vendorId : "";
    if (!existing && requestedVendorId) vendorId = requestedVendorId;
    let restaurantOwner = false;
    if (vendorId) {
      const vendor = await transaction.get(db.collection("vendors").doc(vendorId));
      if (!vendor.exists) throw new HttpsError("failed-precondition", "The restaurant does not exist.");
      if (vendor.get("ownerId") === request.auth!.uid) {
        const owner = await transaction.get(db.collection("owner").doc(request.auth!.uid));
        restaurantOwner = owner.exists && owner.get("active") === true && owner.get("isVerified") === true;
      }
      if (!operator && !self && !restaurantOwner) {
        throw new HttpsError("permission-denied", "You can manage drivers only for your active verified restaurant.");
      }
    } else if (!operator && !self) {
      throw new HttpsError("permission-denied", "Restaurant ownership could not be verified.");
    }

    if (!self && !operator && !restaurantOwner) {
      throw new HttpsError("permission-denied", "You cannot manage this driver profile.");
    }

    if (self) {
      if (current.exists) throw new HttpsError("already-exists", "A driver profile already exists for this account.");
      const verified = !requiresDocumentVerification;
      if (Array.isArray(patch.verifyDocument)) {
        patch.verifyDocument = patch.verifyDocument.map((document) => ({
          ...(document as Data),
          isVerify: verified,
        }));
      }
      const vehicle = isRecord(patch.driverVehicleDetails) ? patch.driverVehicleDetails : {
        vehicleTypeName: "", vehicleImage: "", modelName: "", vehicleNumber: "",
      };
      transaction.create(driverRef, {
        ...patch,
        driverId: uid,
        vendorId: "",
        email: authUser.email ?? "",
        userType: "driver",
        loginType: "email",
        walletAmount: "0.00",
        active: !requiresDocumentVerification,
        isVerified: verified,
        isOnline: false,
        status: "free",
        activeOrderIds: [],
        createdAt: FieldValue.serverTimestamp(),
        driverVehicleDetails: {...vehicle, isVerified: verified},
      });
      return {success: true, created: true};
    }

    let verified = !requiresDocumentVerification || existing?.isVerified === true;
    const verificationDataProvided = "verifyDocument" in profile || "driverVehicleDetails" in profile;

    if (!operator && isRecord(patch.driverVehicleDetails) && existing) {
      const previousVehicle = isRecord(existing.driverVehicleDetails) ? existing.driverVehicleDetails : {};
      const nextVehicle = patch.driverVehicleDetails;
      const comparedVehicleFields = ["vehicleTypeName", "modelName", "vehicleNumber"];
      if (isRecord(profile.driverVehicleDetails) && "vehicleImage" in profile.driverVehicleDetails) {
        comparedVehicleFields.push("vehicleImage");
      }
      const vehicleChanged = comparedVehicleFields.some((field) => previousVehicle[field] !== nextVehicle[field]);
      if (vehicleChanged && requiresDocumentVerification &&
        Array.isArray(existing.activeOrderIds) && existing.activeOrderIds.length > 0) {
        throw new HttpsError("failed-precondition", "Finish active orders before changing a driver's vehicle details.");
      }
      patch.driverVehicleDetails = {
        ...previousVehicle,
        ...nextVehicle,
        isVerified: vehicleChanged && requiresDocumentVerification
          ? false
          : previousVehicle.isVerified === true,
      };
      if (vehicleChanged && requiresDocumentVerification) {
        patch.isVerified = false;
        patch.active = false;
        patch.isOnline = false;
      }
    }

    if (operator && verificationDataProvided) {
      verified = verifiedFrom({...existing, ...patch}, existing, requiresDocumentVerification, requestedVehicleVerified);
      if (!verified && Array.isArray(existing?.activeOrderIds) && existing!.activeOrderIds.length > 0) {
        throw new HttpsError("failed-precondition", "Finish active orders before revoking driver verification.");
      }
      patch.isVerified = verified;
      if (isRecord(patch.driverVehicleDetails)) {
        const vehicle = patch.driverVehicleDetails;
        const vehicleReady = ["vehicleTypeName", "modelName", "vehicleNumber"]
          .every((field) => typeof vehicle[field] === "string" && (vehicle[field] as string).trim().length > 0);
        patch.driverVehicleDetails = {
          ...vehicle,
          isVerified: requestedVehicleVerified ??
            (isRecord(existing?.driverVehicleDetails) && existing.driverVehicleDetails.isVerified === true),
          ...(requiresDocumentVerification && !vehicleReady ? {isVerified: false} : {}),
        };
      }
      if (!verified) {
        patch.active = false;
        patch.isOnline = false;
      }
    }

    if (operator && typeof profile.active === "boolean") {
      if (!profile.active && Array.isArray(existing?.activeOrderIds) && existing!.activeOrderIds.length > 0) {
        throw new HttpsError("failed-precondition", "Drivers with active orders cannot be deactivated.");
      }
      if (profile.active && requiresDocumentVerification && !verified) {
        throw new HttpsError("failed-precondition", "Verify the driver's documents and vehicle before activation.");
      }
      patch.active = profile.active;
      if (profile.active && !requiresDocumentVerification) patch.isVerified = true;
      if (!profile.active) patch.isOnline = false;
    }
    if (Object.keys(patch).length === 0) {
      throw new HttpsError("invalid-argument", "No supported driver profile fields were provided.");
    }

    if (current.exists) {
      transaction.update(driverRef, patch);
    } else {
      if (restaurantOwner) {
        const vehicle = isRecord(patch.driverVehicleDetails) ? patch.driverVehicleDetails : {
          vehicleTypeName: "", vehicleImage: "", modelName: "", vehicleNumber: "",
        };
        transaction.create(driverRef, {
          ...patch,
          driverId: uid,
          vendorId,
          email: authUser.email ?? "",
          userType: "driver",
          loginType: "email",
          walletAmount: "0.00",
          active: !requiresDocumentVerification,
          isVerified: !requiresDocumentVerification,
          isOnline: false,
          status: "free",
          activeOrderIds: [],
          createdAt: FieldValue.serverTimestamp(),
          driverVehicleDetails: {...vehicle, isVerified: !requiresDocumentVerification},
        });
      } else if (operator) {
        const requestedActive = typeof profile.active === "boolean" ? profile.active : false;
        const requestedVerified = verifiedFrom(patch, undefined, requiresDocumentVerification, requestedVehicleVerified);
        if (requestedActive && requiresDocumentVerification && !requestedVerified) {
          throw new HttpsError("failed-precondition", "Verify the driver's documents and vehicle before activation.");
        }
        const vehicle = isRecord(patch.driverVehicleDetails) ? patch.driverVehicleDetails : {
          vehicleTypeName: "", vehicleImage: "", modelName: "", vehicleNumber: "",
        };
        transaction.create(driverRef, {
          ...patch,
          driverId: uid,
          vendorId,
          email: authUser.email ?? "",
          userType: "driver",
          loginType: "email",
          walletAmount: "0.00",
          active: requestedActive,
          isVerified: requestedVerified,
          isOnline: false,
          status: "free",
          activeOrderIds: [],
          createdAt: FieldValue.serverTimestamp(),
          driverVehicleDetails: {...vehicle, isVerified: requestedVerified},
        });
      } else {
        throw new HttpsError("permission-denied", "You cannot create this driver profile.");
      }
    }
    return {success: true, created: !current.exists};
  });
});
