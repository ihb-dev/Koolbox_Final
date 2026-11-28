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
```
cd C:\Koolbox_Final\Koolbox\Database
:: set FIRESTORE_EMULATOR_HOST=localhost:8080 first (see import.js)
npm install && node import.js
```
Seed content (from Database/database.json): 18 collections — settings (incl. admin_commission, platform_fee_settings), zones, vendors (62), products (197), categories, coupons, subscription plans, languages, currencies.

## 3. Create the four test accounts (Firebase Auth in emulator = instant email/password; NO real emails are sent)
- EMULATOR ONLY creates users through the emulator UI at http://127.0.0.1:4000 (Authentication tab).
- Customer / Restaurant owner / Driver / Admin-test users. Activate the vendor + owner docs (active:true, isVerified:true) and driver (active:true, isVerified:true, isOnline:true) via the emulator Firestore data editor — the rules and the order machine rely on them.
- Grant operator capability to the admin-test uid: `cd functions && npm run set-wallet-role -- <ADMIN-UID> walletAdmin` and again with orderOperator (script scripts/set-wallet-admin.js).
- Do NOT paste passwords into chat or commit them. Emulator accounts disappear when you stop the emulator (export with `firebase emulators:export ./emulator-data` to keep them).

## 4. Point the apps at the emulator (debug builds)
- Customer/Restaurant/Driver: debug builds automatically use emulators when `firebase.json` emulator host matches default ports — launch with:
  `flutter run --debug` on each app project.
- Use a real Android device/emulator with `--dart-define=USE_FIREBASE_EMULATORS=true` if wired, or connect the device to the host via `adb reverse tcp:8080 tcp:8080` + `adb reverse tcp:9099 tcp:9099` + `adb reverse tcp:5001 tcp:5001`.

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
