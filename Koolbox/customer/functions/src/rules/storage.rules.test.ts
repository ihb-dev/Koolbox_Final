import * as assert from "node:assert/strict";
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
  });
});

after(async () => {
  await environment.cleanup();
});

test("user image paths are private to the authenticated owner", async () => {
  const ownerStorage = environment.authenticatedContext("customer-1").storage();
  const otherStorage = environment.authenticatedContext("customer-2").storage();
  const file = new Uint8Array([137, 80, 78, 71]);

  await assertSucceeds(uploadBytes(
    ref(ownerStorage, "profileImage/customer-1/avatar.png"),
    file,
    {contentType: "image/png"},
  ));
  await assertSucceeds(getBytes(ref(ownerStorage, "profileImage/customer-1/avatar.png")));
  await assertFails(getBytes(ref(otherStorage, "profileImage/customer-1/avatar.png")));
  await assertFails(uploadBytes(
    ref(otherStorage, "profileImage/customer-1/other.png"),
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
