# Windows: build Customer with the existing debug key

Run these commands in **PowerShell** from the `Koolbox/customer` directory. Install a Flutter SDK compatible with the lockfile (CI currently uses Flutter 3.50.1), Android SDK/build-tools, and a compatible JDK first; `flutter doctor -v` identifies missing tools. Use the project's existing `android/app/google-services.json`; no Firebase configuration is changed.

The Android debug signing configuration points to `$env:USERPROFILE\.android\debug.keystore`. Gradle stops before executing debug tasks if this file is absent instead of generating a replacement. It retains Android's normal debug alias and password defaults and does not change Release signing. This procedure assumes the existing key is a standard Android debug key, not a custom keystore with different credentials.

```powershell
# Stop if the existing key is missing; do not generate or replace one.
$key = Join-Path $env:USERPROFILE '.android\debug.keystore'
if (-not (Test-Path -LiteralPath $key -PathType Leaf)) { throw 'Existing debug.keystore not found. No key was generated.' }
flutter doctor -v
flutter pub get --enforce-lockfile
if ($LASTEXITCODE -ne 0) { throw 'Flutter dependency resolution failed.' }

# Examine the existing certificate locally. Compare SHA-1 with the registered
# Customer Android OAuth certificate before testing Google Sign-In.
keytool -list -v -keystore $key -alias androiddebugkey -storepass android
if ($LASTEXITCODE -ne 0) { throw 'Could not read the existing debug certificate.' }

# No USE_EMULATORS flag: this build connects to the configured Firebase project.
flutter build apk --debug --no-pub
if ($LASTEXITCODE -ne 0) { throw 'Debug APK build failed.' }

# Check the certificate of the actual APK, not only the keystore.
$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } elseif ($env:ANDROID_SDK_ROOT) { $env:ANDROID_SDK_ROOT } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$signer = Get-ChildItem (Join-Path $sdk 'build-tools') -Directory |
  Sort-Object { try { [version]$_.Name } catch { [version]'0.0' } } -Descending |
  ForEach-Object { Join-Path $_.FullName 'apksigner.bat' } |
  Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $signer) { throw 'Android apksigner.bat not found; install Android SDK build-tools.' }
& $signer verify --verbose --print-certs 'build\app\outputs\flutter-apk\app-debug.apk'
if ($LASTEXITCODE -ne 0) { throw 'APK signature verification failed.' }
```

Compare the **APK signer certificate SHA-1**, not the public-key digest, with the Android OAuth SHA-1 for `com.koolbox.customer`. A build succeeding or the local keystore fingerprint alone does not prove the APK's certificate matches Firebase. No key, keystore password or token should be sent to anyone.

The output is `build\app\outputs\flutter-apk\app-debug.apk`. This is a debug APK, not a release and not an emulator-only build. An installed app signed by a different certificate cannot be updated by this APK; do not uninstall a real customer's app or erase its data for testing. Only test with a dedicated test account and the project owner's approval for live Firebase writes. Google Sign-In and creation of `customers/{uid}` must still be verified on the phone; see `GOOGLE_PHONE_TEST.md`. App Check debug-token registration may be needed if enforcement blocks access.
