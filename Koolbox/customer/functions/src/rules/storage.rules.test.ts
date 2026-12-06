import {after, before, test} from "node:test";

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from "@firebase/rules-unit-testing";
import {getBytes, ref, uploadBytes} from "firebase/storage";
import {readFileSync} from "node:fs";

let environment!: RulesTestEnvironment;

before(async () => {
  environment = await initializeTestEnvironment({
    projectId: "demo-koolbox",
    storage: {
      rules: readFileSync("../storage.rules", "utf8"),
    },
    firestore: {
      rules: readFileSync("../firestore.rules", "utf8"),
    },
  });
  // Seed the one Firestore document the storage rules consult: the vendor
  // ownership record used to authorize restaurantImages/{vendorId} writes.
  await environment.withSecurityRulesDisabled(async (context) => {
    const firestore = context.firestore();
    await firestore.collection("vendors")
      .doc("vendor-7")
      .set({id: "vendor-7", ownerId: "owner-1", active: true});
    await firestore.collection("admin").doc("landing-admin").set({
      id: "landing-admin", isActive: true,
      roleId: "e6b30c67-8bcf-4971-aaf7-b5e23284b77b",
    });
    await firestore.collection("admin").doc("regular-admin").set({
      id: "regular-admin", isActive: true, roleId: "admin-role",
    });
  });
});

after(async () => {
  await environment.cleanup();
});

test("profile avatars are readable by signed-in users but writable only by the owner", async () => {
  const ownerStorage = environment.authenticatedContext("customer-1").storage();
  const otherStorage = environment.authenticatedContext("customer-2").storage();
  const anonymousStorage = environment.unauthenticatedContext().storage();
  const file = new Uint8Array([137, 80, 78, 71]);

  await assertSucceeds(uploadBytes(
    ref(ownerStorage, "profileImage/customer-1/avatar.png"),
    file,
    {contentType: "image/png"},
  ));
  // Avatars render app-wide: any signed-in user may read them.
  await assertSucceeds(getBytes(ref(otherStorage, "profileImage/customer-1/avatar.png")));
  // Anonymous access stays denied.
  await assertFails(getBytes(ref(anonymousStorage, "profileImage/customer-1/avatar.png")));
  // Only the owner can write into the folder.
  await assertFails(uploadBytes(
    ref(otherStorage, "profileImage/customer-1/other.png"),
    file,
    {contentType: "image/png"},
  ));
});

test("help-support attachments stay private to the owner and staff", async () => {
  const ownerStorage = environment.authenticatedContext("customer-1").storage();
  const otherStorage = environment.authenticatedContext("customer-2").storage();
  const staffStorage = environment.authenticatedContext("staff-1", {supportOperator: true}).storage();
  const file = new Uint8Array([137, 80, 78, 71]);

  await assertSucceeds(uploadBytes(
    ref(ownerStorage, "helpSupportImages/customer-1/receipt.png"),
    file,
    {contentType: "image/png"},
  ));
  await assertFails(getBytes(ref(otherStorage, "helpSupportImages/customer-1/receipt.png")));
  await assertSucceeds(getBytes(ref(staffStorage, "helpSupportImages/customer-1/receipt.png")));
  await assertFails(uploadBytes(
    ref(otherStorage, "helpSupportImages/customer-1/x.png"),
    file,
    {contentType: "image/png"},
  ));
});

test("driver verification documents are private to the driver and staff", async () => {
  const driverStorage = environment.authenticatedContext("driver-1").storage();
  const otherStorage = environment.authenticatedContext("customer-2").storage();
  const staffStorage = environment.authenticatedContext("staff-1", {orderOperator: true}).storage();
  const file = new Uint8Array([137, 80, 78, 71]);

  await assertSucceeds(uploadBytes(
    ref(driverStorage, "driver_documents/license/driver-1/licence.png"),
    file,
    {contentType: "image/png"},
  ));
  await assertFails(getBytes(ref(otherStorage, "driver_documents/license/driver-1/licence.png")));
  await assertSucceeds(getBytes(ref(staffStorage, "driver_documents/license/driver-1/licence.png")));
  await assertFails(uploadBytes(
    ref(otherStorage, "driver_documents/license/driver-1/x.png"),
    file,
    {contentType: "image/png"},
  ));
});

test("product images are publicly readable but managed only by the owning restaurant owner", async () => {
  const ownerStorage = environment.authenticatedContext("owner-1").storage();
  const otherStorage = environment.authenticatedContext("customer-2").storage();
  const anonymousStorage = environment.unauthenticatedContext().storage();
  const file = new Uint8Array([137, 80, 78, 71]);

  await assertSucceeds(uploadBytes(
    ref(ownerStorage, "productImages/owner-1/burger.png"),
    file,
    {contentType: "image/png"},
  ));
  await assertSucceeds(getBytes(ref(otherStorage, "productImages/owner-1/burger.png")));
  await assertSucceeds(getBytes(ref(anonymousStorage, "productImages/owner-1/burger.png")));
  await assertFails(uploadBytes(
    ref(otherStorage, "productImages/owner-1/x.png"),
    file,
    {contentType: "image/png"},
  ));
});

test("restaurant images require owning the vendor document in Firestore", async () => {
  const ownerStorage = environment.authenticatedContext("owner-1").storage();
  const strangerStorage = environment.authenticatedContext("owner-2").storage();
  const anonymousStorage = environment.unauthenticatedContext().storage();
  const file = new Uint8Array([137, 80, 78, 71]);

  // vendor-7 belongs to owner-1 (see the seed in before()).
  await assertSucceeds(uploadBytes(
    ref(ownerStorage, "restaurantImages/vendor-7/cover.png"),
    file,
    {contentType: "image/png"},
  ));
  await assertSucceeds(getBytes(ref(anonymousStorage, "restaurantImages/vendor-7/cover.png")));
  await assertFails(uploadBytes(
    ref(strangerStorage, "restaurantImages/vendor-7/x.png"),
    file,
    {contentType: "image/png"},
  ));
});

test("uploads require an allowed image type and stay within the size limit", async () => {
  const storage = environment.authenticatedContext("customer-1").storage();
  const path = "helpSupportImages/customer-1";

  await assertFails(uploadBytes(
    ref(storage, `${path}/document.txt`),
    new Uint8Array([1, 2, 3]),
    {contentType: "text/plain"},
  ));
  await assertFails(uploadBytes(
    ref(storage, `${path}/large.png`),
    new Uint8Array(10 * 1024 * 1024 + 1),
    {contentType: "image/png"},
  ));
});

test("anonymous users cannot upload user files", async () => {
  const storage = environment.unauthenticatedContext().storage();
  await assertFails(uploadBytes(
    ref(storage, "helpSupportImages/customer-1/anonymous.png"),
    new Uint8Array([1, 2, 3]),
    {contentType: "image/png"},
  ));
});

test("landing-page images are public but uploads require the owner-admin role", async () => {
  const ownerStorage = environment.authenticatedContext("landing-admin").storage();
  const regularAdminStorage = environment.authenticatedContext("regular-admin").storage();
  const strangerStorage = environment.authenticatedContext("customer-1").storage();
  const anonymousStorage = environment.unauthenticatedContext().storage();
  const file = new Uint8Array([137, 80, 78, 71]);
  const imagePath = "landing_page/logo/brand.png";

  await assertSucceeds(uploadBytes(
    ref(ownerStorage, imagePath), file, {contentType: "image/png"},
  ));
  await assertSucceeds(getBytes(ref(anonymousStorage, imagePath)));
  await assertFails(uploadBytes(
    ref(regularAdminStorage, "landing_page/hero/hero.png"),
    file, {contentType: "image/png"},
  ));
  await assertFails(uploadBytes(
    ref(strangerStorage, "landing_page/hero/hero.png"),
    file, {contentType: "image/png"},
  ));
  await assertFails(uploadBytes(
    ref(ownerStorage, "landing_page/logo/unsafe.svg"),
    file, {contentType: "image/svg+xml"},
  ));
});
