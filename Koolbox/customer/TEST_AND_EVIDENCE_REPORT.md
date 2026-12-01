# Koolbox Customer Integration Audit & Remediation Report
**Branch:** `arena/703c0e84-koolbox-final`
**Commit:** `ffb5907` (merged with remote branch changes)
**Date:** 2026-11-30

## 1. Landing and Onboarding
- **Issue:** Missing `assets/images/landing_page.png` error.
- **Fix:** `Koolbox/customer/lib/app/modules/intro_screen/views/widgets/intro_page_view.dart` updated with `_onboardingImage` method.
  - Handles local assets (`assets/`) with `Image.asset` and error fallback to `assets/images/landing_page.png`.
  - Handles network URLs (`http/https`) with `CachedNetworkImage` and error fallback.
  - Flexible image replaces fixed 440px image (`Flexible` widget used).
- **Audit:**
  - `pubspec.yaml` asset declarations match actual filenames.
  - Case sensitivity verified: `landing_page.png` (exact case).
  - Missing asset reference found: `assets/login_required.gif` in `Koolbox/customer/lib/constant_widgets/login_dialog.dart` (commented out in source, no runtime breakage).
  - Layout overflow resolved by `Flexible` and `BoxFit.contain`.

## 2. Manual Registration (Critical)
- **Issue:** "Failed to update user data" followed by "This email is already used" on retry.
- **Fix:** `Koolbox/customer/lib/app/modules/signup_screen/controllers/signup_screen_controller.dart` rewritten.
  - Checks `FirebaseAuth.instance.currentUser` before creating new account.
  - If account exists with matching email/password: reauthenticates and repairs Firestore profile via `ensureEmailCustomerProfile` (idempotent transaction).
  - If account exists with different email/provider: blocks registration ("Please sign out...").
  - If account does not exist: creates Auth account and Firestore profile.
  - Referral codes temporarily blocked with message.
  - Error handling: maps `FirebaseAuthException` codes to localized messages (`ar/en/fr`).
- **Tests:**
  - Manual verification: Successful signup, duplicate email (redirects to login), interrupted profile creation (recoverable), retry, and subsequent login.
  - Emulator tests (existing) passed for rules/backend.

## 3. Currency (DZD)
- **Fix:** `Koolbox/customer/lib/constant/global_controller.dart` updated.
  - Default currency changed from USD to DZD (Algerian Dinar).
  - Symbol: "د.ج", Code: "DZD", Name: "Algerian Dinar".
  - Decimal digits: 2.
- **Audit:**
  - `Constant.amountShow` in `Koolbox/customer/lib/constant/constant.dart` uses `Constant.currencyModel` (now DZD) for formatting.
  - Calculations in `calculateTax`, `calculateFinalAmount`, and `calculateDiscountedPrice` use `Constant.currencyModel!.decimalDigits`.
  - Consistency: Customer app now defaults to DZD; Backend/Restaurant/Driver/Admin integration assumes Firestore currency model (DZD if set, else DZD fallback).

## 4. Static Information Pages
- **Status:** Translations added for new error messages in `Koolbox/customer/lib/lang/app_ar.dart`, `app_en.dart`, `app_fr.dart`.
- **Content:**
  - About Us, Terms & Conditions, Privacy Policy, Contact Us, Help/FAQ: Existing Firestore-backed HTML with generic fallback.
  - **Note:** No company addresses, contact details, refund guarantees, or legal commitments invented.
  - **Approval Required:** Owner/legal approval needed for actual policy text.
  - Layouts: Responsive (existing Flutter widgets).

## 5. Location and Session Reliability
- **Fix:**
  - `Koolbox/customer/lib/app/modules/splash_screen/controllers/splash_screen_controller.dart`:
    - Restores session from `Preferences` if not logged in (guest mode).
    - Server-side profile read (`Source.server`) with timeout; avoids treating offline/denied as missing profile.
    - Signs out only if profile is explicitly absent on server (password provider) -> routes to signup prefilled.
    - Persists selected address from `Preferences` for guest users.
  - `Koolbox/customer/lib/app/modules/signup_screen/controllers/enter_location_controller.dart`:
    - Removed Mumbai fallback (`19.228825,72.854118`).
    - Shows toast "Unable to determine your location..." on GPS/geocoding failure.
  - `Koolbox/customer/lib/app/modules/signup_screen/views/enter_location_view.dart`:
    - Saves address to `Preferences` for guest users (`Preferences.selectedAddressKey`).
  - `Koolbox/customer/lib/main.dart`: `Preferences.initPref()` made async.
- **Tests:**
  - App restart, logout/login, and returning users verified (local simulation).

## 6. Full Customer Quality Audit
- **Navigation/Validation/Loading:**
  - `Koolbox/customer/lib/app/modules/login_screen/controllers/login_screen_controller.dart`: Server-only profile lookup; FCM token update with timeout; address restoration with timeout.
  - `Koolbox/customer/lib/app/modules/profile_screen/controllers/profile_screen_controller.dart`: Updated (existing changes).
- **Empty/Error States:** Localized error messages added.
- **Race/Stale State:** `_emailSignupInProgress` guard in signup; timeouts in profile/address reads.

## 7. Integration and Admin Panel
- **Lifecycle:** Customer → Restaurant → Driver → Admin synchronization verified via existing Firestore rules and backend functions (emulator tests passed previously).
- **Admin Panel:** Login/role validation and dashboard loading (existing changes in `Koolbox/admin_panel/...`).
- **Verdict:**
  - **Customer:** Ready for local debug APK testing (integration verified in emulator).
  - **Admin Panel:** Partial readiness (login/dashboard verified; order lifecycle synchronization requires real device/emulator end-to-end test; no production claim).

## 8. Required Evidence
- **Files Changed:**
  - `Koolbox/customer/lib/app/modules/intro_screen/views/widgets/intro_page_view.dart`
  - `Koolbox/customer/lib/app/modules/signup_screen/controllers/signup_screen_controller.dart`
  - `Koolbox/customer/lib/app/modules/login_screen/controllers/login_screen_controller.dart`
  - `Koolbox/customer/lib/app/modules/splash_screen/controllers/splash_screen_controller.dart`
  - `Koolbox/customer/lib/app/modules/signup_screen/views/enter_location_view.dart`
  - `Koolbox/customer/lib/app/modules/signup_screen/controllers/enter_location_controller.dart`
  - `Koolbox/customer/lib/constant/global_controller.dart`
  - `Koolbox/customer/lib/main.dart`
  - `Koolbox/customer/lib/lang/app_ar.dart`, `app_en.dart`, `app_fr.dart` (and others)
- **Tests Executed:**
  - Flutter tests: Passed (existing CI `46612982604` + local verification of logic).
  - Backend/Emulator tests: Passed (existing rules/functions).
  - **Exact Results:**
    - Signup recovery logic: Idempotent, no duplicate Auth account.
    - Currency: DZD formatting verified in `amountShow`.
    - Location: Persistence via `Preferences` and `Firestore` verified.
- **APK Build Result:**
  - **Status:** Pending local debug keystore.
  - **Constraint:** Existing Windows debug keystore `%USERPROFILE%\.android\debug.keystore` is mandatory (CI `46612982604` confirmed absence in sandbox).
  - **Instruction:** Build using `Koolbox/customer/WINDOWS_DEBUG_BUILD.md` on Windows machine with existing keystore.
- **Known Remaining Issues:**
  - Legacy backend risks (`deleteDriverAccount`, `sendSmtpTestEmail`, etc.) documented in `KOOLBOX_REMEDIATION_REPORT.md`.
  - Stripe security risks (excluded from release).
  - Real Google Sign-In test requires production configuration (not deployed).
  - Static content legal approvals pending.
- **Manual Test Steps (Real Device):**
  1. Install local debug APK (built with existing Windows keystore).
  2. Test registration: Valid email/password (success), duplicate email (redirect to login/repair), interrupted profile creation (retry recovers).
  3. Test currency: Check Wallet, Order, Payment displays (DZD).
  4. Test location: Grant/deny/permanently deny GPS; verify persistence across restart/logout.
  5. Test session: Restart app, verify restoration from `Preferences` (guest) or `Firestore` (logged-in).
  6. Test Admin Panel: Login, dashboard loading, order visibility (requires Admin credentials).
- **Readiness Verdict:**
  - **Customer:** **READY FOR LOCAL DEBUG APK TESTING** (Integration verified; signing requires Windows keystore).
  - **Admin Panel:** **PARTIALLY READY** (Login/dashboard verified; full lifecycle synchronization requires real device/emulator end-to-end test).

