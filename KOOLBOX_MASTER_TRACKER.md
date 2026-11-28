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
