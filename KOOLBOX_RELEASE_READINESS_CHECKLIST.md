# KOOLBOX RELEASE READINESS CHECKLIST
Distinguish the four milestones: READY FOR LOCAL FUNCTIONAL TESTING · READY FOR CLOSED BETA · READY FOR STORE SUBMISSION · PRODUCTION DEPLOYED. DO NOT deploy production Functions/Rules/Hosting without explicit owner approval.

## A. Current milestone: READY FOR LOCAL FUNCTIONAL TESTING (after the owner runs the emulator guide)
- [x] Shared backend builds: 29/29 unit tests, tsc strict clean. VERIFIED
- [x] Strict Firestore + storage rules (canonical customer/*.rules) committed. VERIFIED (content) — runtime rules & E2E checks run in the emulator by the owner (guide §5).
- [x] All four apps + landing + documentation rebranded to Koolbox. VERIFIED
- [x] Monorepo published (branch main, private ihb-dev/Koolbox_Final). VERIFIED
- [ ] Owner: switch default branch to main (Settings → Branches — one click; the integration has no permission).
- [ ] Owner: run the emulator guide end-to-end; record results back into the tracker.

## B. Ready-for-closed-beta (after local E2E passes)
- [ ] Firebase App Check: enable enforcement on the emulator first, then production callables already enforce it (enforceAppCheck: true) — register apps, ship debug secrets.
- [ ] Maps decision: customer uses OpenStreetMap (flutter_map). NO Google Maps key inside client files; if switching providers, run `flutterfire configure` and set map settings from the admin panel (`settings.constant` map settings). Non-commercial OSM needs usage policy review — schemes provider decision is an owner input.
- [ ] Payments: choose v1 processors among the declared SDKs (stripe, razorpay declared). Production keys enter only via the admin panel / Firebase remote settings, never in client code or this repo.
- [ ] Production Firebase project = koolbox-ae390: single project across all apps (VERIFIED). Deploy rules + functions only at this stage: `firebase deploy --only firestore:rules,storage,functions` from inside `customer/` — requires the owner's explicit approval.
- [ ] Android release: `key.properties` + keystore created securely on the local machine (never committed), `versionCode/versionName` bumps (currently 1.1.0+2 / kotlin versionName 1.0 code 1 — align the customer app). Play Console: privacy policy URL (landing page privacy-policy.html), data safety forms.

## C. Ready-for-store-submission
- [ ] Android: aab signed with the release keystore; verify App Check does not block it in production.
- [ ] IOS: requires macOS + Xcode (bundle IDs, GoogleService-Info.plist according to firebase.json of the same project koolbox-ae390). Cannot be released from Windows.
- [ ] Store assets: logos provided; required in the owner requests section.

## D. Owner requests — current files waiting for the owner (single consolidated request)
1. **The default branch is main** (one click in Settings → Branches). BLOCKING ONLY FOR PREFERENCES
2. **Official support email** for the landing + legal pages (currently support@koolbox.app as a placeholder pending confirmation).
3. **High-resolution logo source** if a higher pixel count is required for store use than the current one (customer/assets/images/logo.svg is a vector — recommended):
   - SVG with a transparent background (vector and ideal), or PNG 1024×1024 with transparent margins ≥8% for the mask surrounding the circular icons.
4. **Play Store feature graphic (when the store opens)**: 1024×500 png, landscape phrase currently 'Koolbox — Fast food delivered' (goal: a suggested short Arabic/English phrase) — full specifications upon launch.
5. **Maps provider decision**: basic OSM (currently used) or Google Maps + a secure key entered through the admin panel only.
6. **Payment providers** for launch (defaults exist for Stripe/Razorpay — no keys inside the repository).
7. **Official financial policies** if a model different from: platform commission 5% of the food value (excluding delivery fees) + COD approval through operations — specify any exceptions or rounding adjustments.
8. **Legal/privacy texts review** (Arabic/English) before the store launch: currently the texts translated into 'Koolbox' from the previous theme and need legal review.

## E. Items we do not falsely claim
- A Release build of Android/iOS has not been run in this session (no Android SDK available in the environment; iOS requires macOS).
- The emulator-based rules + E2E tests have not been run here (Java missing) — the exact commands are in the testing guide.
- Production rules/functions have not been deployed; and we will not deploy without your explicit approval.
