# Koolbox production audit — 2026-11-30

## Decision: NOT production-ready

This is a **partial, evidence-based audit**, not certification of all application screens or deployed Firebase configuration. Do not deploy rules/functions or publish an app based on this document. Source inspection, tests and unresolved risks are distinguished below. The working branch and draft PR preserve the existing project; no production data was accessed or changed.

## Architecture observed

- Four Flutter applications use Firebase Auth, Firestore, Storage and related services. Their source trees contain approximately 274 Customer, 287 Restaurant, 254 Driver and 351 Admin Dart files. This is not a line-by-line review of all of them.
- `customer/firebase.json` points to `customer/firestore.rules`, `customer/storage.rules` and `customer/functions` as the configured backend. The Admin project also contains a separate broad, explicitly temporary rules file; a Firebase database has one deployed ruleset. The deployed ruleset and deployed functions were not inspected.
- Customer calls `createOrder` and `transitionOrder`; Restaurant and Driver call `transitionOrder`. Functions implement transaction/state logic and idempotency. The Customer has a SQLite cart. Order data is read through Firestore and the mobile apps use different status models. Admin also directly accesses Firestore.
- Google login, maps, profile, notifications and operational screens exist in source; their presence does not demonstrate a functional integrated workflow.

## Security and integration findings

Severity is assessed from the repository's configured rules and source; actual production impact depends on deployed configuration. Each requires emulator/device verification.

1. **HIGH — Admin panel conflicts with canonical rules.** `admin_panel/lib/app/modules/login_page/controllers/login_page_controller.dart` reads `admin/<uid>` and role documents. `customer/firestore.rules` has no `admin` or role match and ends in default deny. Customer administrative listing is also denied by its owner-only customer rule. Under the checked-in canonical rules, these admin operations cannot work as written. The separate `admin_panel/firestore.rules` is broad and not a safe drop-in solution. **Action:** design role-specific server-authorized admin operations/claims and least-privilege rules; test admin and ordinary-user access, suspension and revocation in the emulator. Do not deploy either alternative blindly.
2. **HIGH — Customer tracking conflicts with driver privacy rules.** Customer tracking controllers subscribe directly to `driver/<driverId>`, but the canonical driver read rule allows the driver, privileged claims, or the vendor owner, not the customer. Under those rules, a normal customer cannot read that document. **Action:** provide a minimal order-scoped tracking projection/service authorized against the relevant order; never expose the driver's full private record; test assigned and unrelated customers.
3. **HIGH — Referral flow conflicts with rules and server-side credits are absent.** Signup reads referral codes by query and writes referral records, while `customer/firestore.rules` denies referral writes and restricts reads. `addReferralAmount` explicitly does not credit wallets. **Action:** implement a validated, idempotent, abuse-resistant server-side referral flow and migrate clients; do not permit direct wallet mutation. Test retries and unauthorized referrals. Until then, don't represent referrals as operational.
4. **HIGH — Product ownership could be reassigned by the current owner.** The prior rule authorized an update using the existing vendor but did not require the new `vendorId` to remain unchanged. This branch adds an immutability check and an emulator regression test. **Status:** code changed and TypeScript compiled; rules test not executed, rules not deployed. **Action:** run positive/negative emulator tests and review legitimate product transfer requirements before deployment.
5. **HIGH — Client calls absent from configured backend exports.** Restaurant calls `deleteDriverAccount`; Admin calls `sendSmtpTestEmail`; neither is exported by `customer/functions/src/index.ts`. Other deployments or legacy backends were not verified. **Action:** inventory deployed endpoints and safely implement/migrate these operations with appropriate role, ownership, audit and rate controls, or clearly mark them unavailable; test authorization. Never accept credentials into logs.
6. **HIGH — Authentication and device integration unverified.** Customer's Google initialization race is addressed in the draft, but actual OAuth/SHA/Firebase configuration, account creation, cancellation, network failures and release signing were not tested. Restaurant and Driver still call `initializeGoogleSignIn()` without awaiting it. **Action:** review their initialization and test all three app IDs/certificates and providers on devices; do not claim success from source review.
7. **HIGH — Real order journey and security rules unverified.** Lifecycle unit tests cover important state transitions but do not prove Firestore transactions, deployed rules, cross-app streams, FCM, duplicate concurrency or delivery. **Action:** run the rules tests and Functions emulator E2E test with isolated demo data, then complete the four-app journey on devices, including duplicate, denial and offline scenarios. Existing E2E test is backend-only, not UI integration.
8. **MEDIUM — Node dependency compatibility.** `npm ci` on Node 22.22.3 emitted `EBADENGINE` warnings: several installed Firebase dev packages require Node >=24.12.0, while functions declare Node 22. Unit tests passed, but emulator tooling needs a compatible, reproducible Node/tool version strategy. **Action:** select and verify supported dev dependency versions/runtime before CI or deployment; do not blindly bump production runtime.
9. **MEDIUM — Dependency advisories.** `npm audit --omit=dev` reported 9 moderate, 0 high and 0 critical advisories at audit time. Some suggested fixes are major upgrades. **Action:** assess actual exploitability, update under a tested dependency plan and rerun audit. Audit results are time-dependent and do not cover Flutter packages or source code vulnerabilities.
10. **MEDIUM — Rules and API coverage incomplete.** Restaurant product/offer, profile and account actions; Driver location, documents, rejected-order history; Admin reports/support; Customer images, favorites and offline behavior need explicit rules-to-client contract checks and device testing. Review authorization around product creation, reviews, profile fields and public settings; no blanket rule relaxation.
11. **MEDIUM — Android notification channels and iOS sound.** Android now includes the existing order sound; a previously created Android channel may retain old sound settings. Customer iOS still lacks the referenced bundled `order_sound.wav`. **Action:** test fresh and upgraded installations and bundle/test iOS sound in a suitable Xcode environment if iOS is in scope.
12. **HIGH — Release validation missing.** Release was configured to use debug signing and hard-coded Android version numbers; the draft replaces this with Flutter version values and explicit original-key configuration. This has not been built. **Action:** verify Gradle, compile/target/min SDK, package ID, original upload certificate, Play version code, App Check, R8 policy, icon and splash on a provisioned build machine. Do not create a replacement key.

## Changes in the draft branch

- `customer/lib/app/modules/login_screen/controllers/login_screen_controller.dart`: await/share Google initialization and retry after failure; not device verified.
- `customer/android/app/build.gradle.kts`: use Flutter version and require local original release-signing properties for standard release build tasks; no debug signing fallback; not Gradle verified.
- `customer/lib/main.dart`: fail rather than continue after a partial emulator configuration exception. This does **not** detect every unreachable emulator or isolate FCM/App Check.
- `customer/lib/utils/notification_service.dart` and `customer/android/app/src/main/res/raw/order_sound.wav`: avoid background-isolate navigation and supply existing platform sound for Android.
- `customer/firestore.rules`: disallow product vendor reassignment while preserving owner update/delete permissions. No deploy performed.
- `customer/functions/src/rules/firestore.rules.test.ts`: regression coverage for product ownership; requires Firestore emulator to execute.
- `customer/functions/scripts/emulator-e2e-order.test.js`: fail closed unless demo project and local emulator hosts are supplied; renew operator token after granting claims. Emulator run still required.
- `customer/test/user_model_privacy_test.dart`: verify profile serialization omits password; Flutter test not executed.
- `KOOLBOX_ACTUAL_APP_TESTING_GUIDE.md`, `customer/CUSTOMER_RELEASE_GUIDE.md`: safer emulator instructions and Android signing/update checklist.

## Evidence and execution status

- **Passed:** `npm ci --ignore-scripts --no-audit --no-fund` (with engine/deprecation warnings); `npm test` on Node 22.22.3: TypeScript compilation succeeded, 29 unit tests passed, 0 failed. These test pure lifecycle/validation/settings logic, not full backend or application integration.
- **Passed:** `node --check` for emulator E2E script; local checks show missing emulator hosts and a non-demo project cause the script to fail before running. `git diff --check` passed. Android XML and Firebase JSON parsed; Android notification WAV was readable. These are not Flutter or emulator tests.
- **Attempted but did not run:** `npm run test:rules` compiled TypeScript, then failed with `firebase: not found` (exit 127). Java is also absent. The new rule and its regression test are therefore unverified.
- **Not run:** Flutter analyze, Flutter unit/widget/integration tests for any app, Firebase rules/storage/emulator E2E, Android builds, actual Google login, FCM, location, device and cross-application workflow. Flutter/Dart, Java, Android SDK/ADB and Firebase CLI are not available in this environment. No APK or AAB was produced.
- **Not reviewed comprehensively:** every screen, complete git history (checkout is shallow), deployed Firebase rules/functions, cloud IAM/OAuth configuration, signing keys, actual Play track or production data.

## Release and CI checklist

- [ ] Provision compatible Flutter/Dart, Android SDK/JDK, Firebase CLI and Node versions; run analysis/tests in all four apps.
- [ ] Run Firestore/Storage rules tests and backend E2E with local emulators and demo project only. Address the conflicts above and rerun.
- [ ] Verify full customer → restaurant → driver → customer → admin workflow, cancellation, duplicate operations, permission denial and interrupted network on devices.
- [ ] Configure and test Firebase Google provider, OAuth IDs and SHA-1/SHA-256 for debug, original upload key and Play signing certificate as applicable. Never send keys/passwords in chat or Git.
- [ ] Confirm latest Play version code and original signing continuity; follow `customer/CUSTOMER_RELEASE_GUIDE.md`. Build and verify a test APK and original-key-signed release APK/AAB only on a trusted build machine.
- [ ] Review icon/splash, accessibility, policy forms, permissions, App Check and notification channels on actual devices.
- [ ] Configure CI only after versions/build steps are validated. Use protected secrets and restricted artifact access; separate unsigned/debug CI from manually approved signed release jobs. No automatic Firebase deployment or Play upload.
- [ ] Owner reviews the draft PR and approves any subsequent deploy/upload explicitly.
