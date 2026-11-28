# KOOLBOX MASTER TRACKER
**Authoritative engineering memory for the Koolbox platform mission.**
Status labels: `VERIFIED` (passed actual validation) · `IMPLEMENTED` (source changed, not fully verified) · `BLOCKED` (needs external input) · `NOT IMPLEMENTED` (work remains).

---

## 1. Repository & workspace state
| Item | Value | Status |
|---|---|---|
| Authoritative local workspace (owner) | `C:\Koolbox_Final` | VERIFIED (sandbox mirror `/workspace`) |
| Current origin | `https://github.com/ihb-dev/Koolbox_Final` (private) | VERIFIED |
| Branch | `master` → new working branch `main` | VERIFIED |
| History | `0ef65cf` baseline snapshot · `36b7145` "Fix customer directory tracking" (IHB DEV) | VERIFIED |
| Customer nested gitlink `cb83bac` | REPLACED by 548 real files in `36b7145` | VERIFIED |
| New private repo `koolbox-platform` | NOT CREATED — integration token cannot createRepository (403). Owner manual step pending | BLOCKED |

### Verified sandbox backups
- `/tmp/Koolbox_Final_PRE_GITHUB_BACKUP` — state at `0ef65cf` · 1,676 files · diff -r exit 0
- `/tmp/KB_CUSTOMER_ARRIVED_BACKUP` — state at `36b7145` + Database extraction · 2,236 files · diff -r exit 0
- Owner Windows backup command (run in CMD as admin):
  `robocopy C:\Koolbox_Final C:\Koolbox_Final_PRE_GITHUB_BACKUP /E /COPYALL /XJ /R:1 /W:1`

## 2. Ecosystem map (one monorepo)
| App | Dir | Tech | Identifier | Version |
|---|---|---|---|---|
| Customer | `Koolbox/customer` | Flutter/GetX | `com.koolbox.customer` · label "Koolbox" | 1.1.0+2 |
| Restaurant | `Koolbox/restaurant` | Flutter/GetX | `com.koolbox.restaurant` · "Koolbox Restaurant" | 1.1.0+2 |
| Driver | `Koolbox/driver` | Flutter/GetX | `com.koolbox.driver` · "Koolbox Driver" | 1.1.0+2 |
| Admin Panel | `Koolbox/admin_panel` | Flutter Web/GetX | web | 1.1.0+2 |
| Landing page | `Koolbox/landing_page` | Static HTML/CSS/JS | — | — |
| Legacy backend | `Koolbox/function/functions` | Node 24 · JS · firebase-admin ^13.6 · firebase-functions ^7 · nodemailer | — | — |
| Canonical backend (dev target) | `Koolbox/customer/functions` | Node 22 · TypeScript · firebase-admin ^13.4 · firebase-functions ^6.4 | — | — |
| Seed/test data | `Koolbox/Database` | database.json (18 collections) + import.js/export.js | — | — |
| Docs | `Koolbox/documentation` | Static HTML | — | — |

**Single Firebase project for ALL apps: `koolbox-ae390`** — VERIFIED.

## 3. Backend dual-source
- Legacy JS surface: assignOrder (trigger), deleteDriverAccount (callable), deleteCustomerInAuth (trigger), assignQueuedTickets (trigger), createStripeSession (HTTP), sendSmtpTestEmail, sendTransactionalEmail.
- Canonical TS surface: adminCreditWallet, transferWallet, confirmCashCollected, createOrder, transitionOrder, getPublicCustomerSettings, queueCustomerEmail + notifications helpers. Tests: wallet validation, orders lifecycle, public settings, firestore rules, storage rules (emulator `demo-koolbox`).
- `functions/scripts/set-wallet-admin.js` sets walletAdmin/orderOperator custom claims (ADC — no secrets).
- Decision: TS = development target; legacy JS preserved until migration verified; NO competing implementations.

## 4. Rules & security
- **Canonical strict Firestore rules: `Koolbox/customer/firestore.rules`** — customer self-create with wallet=0 only; updates deny walletAmount/userType/isActive/rewardPoints; orders read-only for customer/own vendor/assigned driver/order-admin claims; ALL order writes server-only; wallet_transaction & wallet_operations read-own/server-write; default deny-all. KEEP STRICT.
- **Strict Storage rules: `Koolbox/customer/storage.rules`** — own profileImage/helpSupportImages only, ≤10MB, image/jpeg|png|webp; default deny. Vendor/driver/admin storage paths to be reconciled.
- `admin_panel/firestore.rules` = TEMPORARY admin-only all-access policy (admin doc roleId `e6b30c67-8bcf-4971-aaf7-b5e23284b77b`, isActive). Conflicts with canonical set (one ruleset per project). PLAN: retire after migrating admin privileged writes onto authorized callables + custom claims. Never deploy with customer app active.
- Commission rule (owner-confirmed): **5% of eligible food value, excluding delivery fees.** Nothing else invented.

## 5. Branding
Approved colors: Primary `#FF790F` · Secondary `#FE4A10` · Lime `#B9F22B` · Dark BG `#111111` · Light BG `#F9F8F4` · Light Surface `#FFFFFF` · Light 2nd `#F4F4F5` · Light border `#E4E4E7` · Light text `#18181B` · Light 2nd text `#71717A` · Dark surface `#1C1C22` · Dark elevated `#25252B` · Dark border `#3F3F46` · Dark 2nd text `#A1A1AA`.
Existing assets: customer koolbox_full_logo.jpg · koolbox_symbol.jpg/png · splash_logo.png/svg · logo.svg; driver ic_splash_logo.svg · place_logo.png; restaurant logo.svg · splash_logo_dark/light.png; admin logo.png; landing logo.svg (OLD Go4Food mascot → official artwork pending).
Old-brand references: 13 Dart + 8 non-Dart files (landing copy, admin lang files, admin constants/main) + customer MainActivity.kt directory path (package decl already com.koolbox.customer).

## 6. Toolchain (sandbox)
git ✓ · gh 2.102 (push ✓ verified, createRepository ✗ 403) · node v24.15.0 (customer functions engines=node 22 — compatible for local build/test) · npm 11.12.1 · python3 ✓. flutter/dart NOT installed — mitigation: Flutter SDK install attempt for analyze/web; Java needed for Gradle + emulator rules tests (NOT installed).

## 7. Secrets & publication hygiene
- Full-tree scan: NO private keys / keystores / service accounts / .env. Firebase client keys exist only in client config (google-services.json ×2, firebase_options.dart ×2, firebase-messaging-sw.js) — intentionally preserved (client-side identifiers, not server credentials).
- New root .gitignore: OS junk, IDE, Flutter/Dart build outputs, node_modules, emulator logs, defensive secret patterns (jks/keystore/key.properties/serviceAccount*.json/pem/p8/p12/.env*), agent dirs, duplicate archives.
- Untracked (kept on disk + backups): admin_panel.zip (verified older duplicate of admin_panel dir), Database.zip (contents extracted → `Koolbox/Database/`), firestore_index.zip (older duplicate: same indexes VERIFIED + obsolete allow-all rules), restaurant Gradle problems-report.html (generated).

## 8. Initial audit backlog
1. Reconstruct `customer/android/app/google-services.json` from firebase_options.dart (client config) — Android build prerequisite. NOT IMPLEMENTED
2. Move MainActivity.kt to `android/.../kotlin/com/koolbox/customer/` (old-brand dir). NOT IMPLEMENTED
3. TS backend: npm install, build, unit tests (node24 vs engines 22). NOT IMPLEMENTED
4. Install Flutter SDK → flutter analyze ×4 apps, fix errors. NOT IMPLEMENTED
5. Replace remaining go4food copy (21 files) incl. landing page + admin languages. NOT IMPLEMENTED
6. Admin financial flows: migrate privileged direct writes → authorized callables under strict rules. NOT IMPLEMENTED
7. Landing page official artwork. BLOCKED (owner)
8. Maps provider decision (OSM vs Google credentials), payment processors for v1, signing. BLOCKED (owner)

## 9. Owner inputs pending (consolidated)
- Create private repo `ihb-dev/koolbox-platform` (or approve `main` branch on existing repo).
- Official logo/splash/launcher source artwork after visual audit (specs to follow).
- Maps + payments production credentials; Android signing; iOS steps (macOS-only) documented.

## 10. Worklog
- [P0–1] Workspace inspected; gitlink resolved via owner commit 36b7145; backups verified (×2, diff-clean). VERIFIED
- [P2] Root .gitignore; junk untracked; Database extracted+tracked; staged list reviewed. VERIFIED
- [P3] Master tracker created. VERIFIED
- [P2] Published to existing repo on branch `main` (owner decision): commits 953ac86 → 3283d89 → 87f4528 → a98a7db; remote tree verified via GitHub API (all 8 ecosystem dirs incl. customer/functions/src). Default-branch switch to `main` = optional one-click owner step (API 403). VERIFIED
- [P12/16] Backend npm ci reproducible (both sources, zero errors); dead draft wallet.ts/orders.ts removed (they shadowed real impls, broke build); tsc clean build (13 outputs); **21/21 unit tests PASS** (lifecycle role enforcement, wallet validation, settings sanitization). Legacy JS `node --check` OK. VERIFIED
- [P5/6] Go4Food→Koolbox sweep completed: ~40 files (admin strings/langs, landing copy/legal, docs SVGs, legacy emails, seed vendor name, docs CSS); official Koolbox vector logo propagated to landing+docs; admin FCM topics go4food-*→koolbox-* (production bug fix — apps subscribe koolbox-*); remaining go4food references = 0. VERIFIED
- [P6/19] customer google-services.json reconstructed (client config, mirrors restaurant/driver values) + tracked; MainActivity.kt moved to com/koolbox/customer. VERIFIED
- [Env] Flutter 3.50.1 (exact owner version, Dart 3.14.0) tarball downloaded 1.5GB; extraction in progress. VERIFIED(download)
- [P8–14 engineering] Server-side order lifecycle COMPLETED for the full workflow: + restaurant_ready (additive foodReady), restaurant_complete_takeaway (wallet → completed; cash → operator-confirmed audited path), driver_accept, driver_reject (clears assignment + appends rejection + driver activeOrderIds cleanup inside the same txn), assign_driver now authorized for the restaurant owner on own self-delivery drivers (driver.vendorId verified server-side) and after driver rejections; operator cash confirmation completes takeaway. **29/29 backend unit tests PASS.** VERIFIED
- [P14] Firestore rules extended STRICTLY (canonical customer/firestore.rules): driver self-service reads/updates (availability/location/token/profile only; walletAmount/active/isVerified/activeOrderIds/rotation/vendorId locked), owner own-doc (walletAmount/remainingOrders/active/isVerified locked at rule level), vendor profile writes restricted to the owning restaurant owner with a hasOnly() field allowlist, product CRUD restricted to the vendor's owner. Default deny-all retained. IMPLEMENTED (runtime verification via emulator rules tests pending Java)
- [P9/10 client] Restaurant + Driver migrated OFF direct order/driver/wallet writes: new OrderTransitionService (transitionOrder callable, us-central1, fresh idempotency keys) in both apps; FireStoreUtils.updateOrder now translates legacy status intents into authorized server actions; restaurant client wallet writes (setWalletTransaction/updateUserWallet/addPaymentInWalletForRestaurant/ETA writes) neutralized as server-authoritative; driver auto-reject timers use driver_reject; customer restaurant rejection refund now happens atomically server-side. Legacy + lifecycle statuses display side by side. IMPLEMENTED (publication pending analysis)

## 11. Flutter analysis session (Flutter 3.50.1 / Dart 3.14.0 — exact owner versions)
- restaurant: 150 issues (lint/infos), 0 compile errors. VERIFIED
- driver: 170 issues, 0 compile errors after adding cloud_functions ^6.3.3 (was missing). VERIFIED
- admin_panel: 285 issues (lint/infos), 0 compile errors. VERIFIED
- customer: 226 issues — includes CONFIRMED PRE-EXISTING BUG in track_order (flutter_map v7 API PolylineLayer/TileLayer usage against flutter_map ^8.3.0 + google_maps_flutter classes referenced without the package in pubspec; order_screen LatLng sites affected). NEXT SESSION: migrate track_order to the flutter_map 8 polyline API or pin flutter_map 7.x — then re-analyze.
- Lockfile policy: restaurant/pubspec.lock restored to committed state (sandbox-only platform churn); driver/pubspec.lock updated intentionally (new required dependency).

## 12. Confirmed bugs (pending)
1. customer track_order map screen (see section 11) — template flutter_map major-version gap. NOT IMPLEMENTED
2. Admin panel privileged direct writes still client-side (Phase 11 Stage B migration to callables + design ofvendors earnings/commission posting under the confirmed 5% rule). NOT IMPLEMENTED
3. Legacy auto-assign trigger (function/functions assignOrder) interplay with TS transitions: legacy stays assignment engine until full migration — validate in emulators next session. IMPLEMENTED (plan) / runtime NOT IMPLEMENTED
