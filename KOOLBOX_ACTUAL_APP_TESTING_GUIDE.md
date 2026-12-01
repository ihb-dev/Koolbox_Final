# KOOLBOX ACTUAL APP TESTING GUIDE
One safe shared environment for all four apps. Never test against production data.

## 0. Prerequisites (owner Windows machine)
- Flutter 3.50.1, Dart 3.14.0, Node.js (22 recommended — matches functions `engines`), Firebase CLI 15.x, **Java JDK 17** (required by the Firestore/Storage emulators).
- Never use production Firebase project `koolbox-ae390` for testing.

## 1. Start the shared test backend (Firebase Emulator Suite)
```
cd C:\Koolbox_Final\Koolbox\customer
firebase emulators:start --only functions,firestore,storage,auth --project demo-koolbox
```
- Functions deploy from `functions/` (TypeScript canonical backend; emulators auto-load `customer/firestore.rules` + `customer/storage.rules` via firebase.json emulators config).
- Rule tests + unit tests without the UI: `cd functions && npm run test:rules` (runs 21 rules+storage assertions) and `npm test` (29 unit tests).

## 2. Load deterministic seed data
Do not run `Database/import.js` as an emulator seed without first reviewing and adapting it: it requires `config.json` containing a service account, and does not itself verify the target project or emulator host. A safe, independently verified emulator-only seeding procedure is still needed. Never use or commit production credentials for test seeding.

## 3. Create the four test accounts (Firebase Auth in emulator = instant email/password; NO real emails are sent)
- The checked-in customer/firebase.json disables the Emulator UI. Create test users with an Auth emulator client, or explicitly enable the UI locally before using it. Do not create test accounts in the production project.
- Customer / Restaurant owner / Driver / Admin-test users. Activate the vendor + owner docs (active:true, isVerified:true) and driver (active:true, isVerified:true, isOnline:true) via the emulator Firestore data editor — the rules and the order machine rely on them.
- Grant operator capability to the admin-test uid: `cd functions && npm run set-wallet-role -- <ADMIN-UID> walletAdmin` and again with orderOperator (script scripts/set-wallet-admin.js).
- Do NOT paste passwords into chat or commit them. Emulator accounts disappear when you stop the emulator (export with `firebase emulators:export ./emulator-data` to keep them).

## 4. Point the apps at the emulator (debug builds)
- **Customer does not use the emulators automatically**, even in debug mode. For an Android emulator run `flutter run --debug --dart-define=USE_EMULATORS=true` from `customer/`. Confirm the `KOOLBOX EMULATOR MODE ACTIVE` startup log before testing. Customer targets Auth 9099, Firestore 8180, Functions 5001 and Storage 9199; its Android emulator host defaults to `10.0.2.2`.
- The configured emulators bind to `127.0.0.1` on the host. For a USB-connected device, use `adb reverse tcp:8180 tcp:8180`, `adb reverse tcp:9099 tcp:9099`, `adb reverse tcp:5001 tcp:5001`, and `adb reverse tcp:9199 tcp:9199`, then run Customer with `--dart-define=USE_EMULATORS=true --dart-define=EMULATOR_HOST=127.0.0.1`.
- Emulator mode covers Auth, Firestore, Functions and Storage only; other services such as FCM and App Check are not emulated by this switch. The app's Firebase options still identify the configured Firebase project; validate project IDs, emulator connectivity and Android HTTP/network settings in an isolated test environment before entering test data. Do not assume an unreachable emulator is automatically detected at startup.
- These flags are specific to Customer. Verify the Restaurant, Driver and Admin emulator configuration independently before testing them; do not assume they connect automatically.

## 5. End-to-end scenario (the mission's 17-step workflow)
1. Customer signs in → browses → picks dishes → cart → checkout (wallet or COD).
2. Place order → the createOrder callable prices items server-side, validates zone/address, writes order `pending`/`awaiting_restaurant` + audit event.
3. Restaurant receives the order (new-order stream). Tap Accept → restaurant_accept → order `preparing`.
4. (Optional) Reject path on a second order → restaurant_reject → server-side wallet refund for paid orders (check customer's wallet_transaction entry).
5. Restaurant marks Order Ready → restaurant_ready; assigns own driver (self-delivery) → assign_driver.
6. Driver receives assignment → accepts (driver_accept) → picks up (driver_pickup → order 'on the way').
7. Driver reports delivered; cash orders: driver_report_cash; let the auto-reject timer expire once to exercise driver_reject + reassignment.
8. Customer confirms receipt → order completes (wallet already paid; COD completes after operator_confirm_cash).
9. Admin grants/credits via admin flow using the walletAdmin claim (only authorized operators succeed; restaurant/driver attempts get permission-denied).
10. Duplicate protection: tap any action button twice quickly — the machine's idempotency keys ensure a single transition (second call reports duplicate).
11. Unauthorized probes: try a restaurant-side wallet operation and a driver-side wallet operation — both must fail with permission-denied logs from the emulators.

## 6. Admin panel + landing page
- Admin: `cd admin_panel && flutter run -d chrome` (against the same emulator project) or `flutter build web`.
- Landing: `cd landing_page && python -m http.server 8000` → open http://localhost:8000 (official Koolbox logo fallback copy).

## 7. Stop everything
- Ctrl+C the emulators/servers. `firebase emulators:export ./emulator-data` first if you want to resume the same state.
