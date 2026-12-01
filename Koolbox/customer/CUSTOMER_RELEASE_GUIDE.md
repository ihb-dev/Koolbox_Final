# Customer Android: testing and release

This guide describes the intended process, not a claim that the build or services have been verified. Run from `Koolbox/customer`. This repository does not contain a release keystore, passwords, or a CI release-signing setup. Do not put them in Git or chat.

## Before testing

- Install a Flutter SDK compatible with `pubspec.lock`, Android SDK and a compatible JDK. Run `flutter doctor -v`, accept Android licenses, then `flutter pub get`, `flutter analyze` and `flutter test`. Dependency and Android tooling compatibility still needs verification on a real build machine.
- Follow the corrected `../../KOOLBOX_ACTUAL_APP_TESTING_GUIDE.md`; emulator mode is explicit, not automatic. FCM and App Check are not covered by the emulator switch. Do not use production data.
- Test authentication, registration, location permissions, cart, checkout, order status, tracking and notifications on an Android emulator and physical device. Include denied permissions, cancellation, offline/network recovery and application restart.

## Google Sign-In

1. In the correct Firebase project, enable the Google provider and ensure Android application ID `com.koolbox.customer` is registered.
2. Register the SHA-1 and SHA-256 fingerprints of the relevant debug and original release/upload certificates. If Play App Signing is used, also register the Play app-signing certificate fingerprints from Play Console. Never share the private keys or passwords. Obtain fingerprints locally via `keytool -list -v -keystore <path> -alias <alias>` or the Play Console; follow your organization's secure procedures.
3. Download the updated `google-services.json` for this exact Android app using Firebase's normal configuration process. Verify the web OAuth client ID supplied via `clientIdForGoogleLogin` in public customer settings belongs to the same Firebase project. The app initializes Google Sign-In once, using that setting when available; an empty value falls back to platform configuration. Confirm settings load before testing.
4. Test sign-in, cancellation, existing and new accounts on actual debug and release-signed builds. Configuration alone is not proof of success.

## Test APK

`flutter build apk --debug` creates `build/app/outputs/flutter-apk/app-debug.apk`. Debug APKs use the local debug certificate, are for testing only, and must not be treated as store releases. Its fingerprint can differ from other machines' debug certificates.

## Release signing and AAB

1. Preserve and securely back up the **original** upload/release keystore and alias. If the original key is unavailable, resolve recovery with Google Play before release; do not silently generate a replacement.
2. Create the ignored `android/key.properties` locally (never commit it), using the existing key:

   ```properties
   storeFile=/absolute/path/to/original-upload-key.jks
   storePassword=<local password>
   keyAlias=<existing alias>
   keyPassword=<local password>
   ```

   A relative `storeFile` is resolved relative to `android/app`. Gradle release builds require all four properties and do not fall back to debug signing. Ensure the key matches the existing Play upload certificate.
3. Verify the latest published version code in Play Console. Update `version: x.y.z+N` in `pubspec.yaml` to a version code **strictly greater** than all previous releases; the checked-in value alone does not establish the next valid code. Android reads the name and code from Flutter. Alternatively use Flutter's `--build-name` and `--build-number` overrides consistently.
4. Run `flutter analyze`, `flutter test`, then `flutter build appbundle --release`. The signed output is expected at `build/app/outputs/bundle/release/app-release.aab`. Verify the output and its signing certificate locally (e.g. `jarsigner -verify -verbose -certs <aab>` and compare the certificate fingerprint against the expected upload certificate).
5. Test an appropriately signed release build and review Google Sign-In, App Check/Play Integrity, maps, permissions and notifications. Upload to a Play testing track only after owner approval; this project does not upload automatically.

For each future update: change code, increase the version/build number, run analysis and tests, build and verify an AAB with the original key, then request owner approval before any Play upload. Do not deploy Firebase rules/functions as part of this process.

CI release automation is intentionally not configured until the Flutter/Android build is verified and the owner chooses an approved secret and keystore handling procedure. Never put credentials or signing files in workflow artifacts.
