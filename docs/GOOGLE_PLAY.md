# Publishing Olympus View on Google Play

This document describes the Play-specific release path. It is intentionally separate from the GitHub APK release path.

## Important: permanent signing model from v1.3.6

Releases through `v1.3.5` used a temporary legacy Android debug certificate. Starting with **v1.3.6**, Olympus View intentionally switches once to a permanent production signing identity.

Users of `v1.3.5` and older direct APKs must uninstall the old app and install `v1.3.6` once because Android does not allow an APK signed by an unrelated certificate to replace the installed package. After that one-time migration, normal GitHub self-updates work again.

### Recommended cross-store model

Use **two different private keys**:

1. `olympus-app-signing.p12` — the long-lived **production app-signing key**. GitHub/direct APK releases are signed with this key. When enrolling the new Play listing in Play App Signing, choose **Change app signing key / provide your own key** and securely provide this same key through the Play Console PEPK flow. This keeps the final APK signing certificate identical for GitHub and Google Play distributions.
2. `olympus-play-upload.p12` — a separate **Google Play upload key**. GitHub Actions uses this key only to sign the AAB uploaded to Play. Google verifies the uploader and then signs delivered APKs with the production app-signing key held by Play App Signing.

Do not use the old debug certificate for either role. Do not commit either private PKCS12 keystore to Git.

Google recommends keeping the upload key separate from the app-signing key. The upload key can be reset through Play if it is lost or compromised; the app-signing identity is the durable identity users' Android devices trust for updates.

## 1. Preserve existing permanent keys

Both permanent keys already exist for this project. Verify their certificate fingerprints against the latest published APK and the pinned GitHub Actions fingerprints before enrollment. Do not generate replacement keys. The following generation instructions apply only to a new, unsigned project identity.

### Historical first-time key setup

From PowerShell at the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\generate_android_signing_keys.ps1
```

The script creates private signing material under `%USERPROFILE%\.olympus-view\signing\`, writes `android/key.properties` for local GitHub/direct release builds, and creates a temporary `github-secrets.txt` containing the values needed for GitHub Actions.

**Immediately make at least two protected backups of both PKCS12 files.** Never regenerate `olympus-app-signing.p12` after publishing v1.3.6.

## 2. Configure GitHub Actions secrets

Repository -> Settings -> Secrets and variables -> Actions.

| Secret | Purpose |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | production app-signing PKCS12 keystore for GitHub APK/AAB releases |
| `ANDROID_KEYSTORE_PASSWORD` | app-signing keystore password |
| `ANDROID_KEY_ALIAS` | `olympus-app-signing` |
| `ANDROID_KEY_PASSWORD` | app-signing private-key password |
| `ANDROID_SIGNING_CERT_SHA256` | pinned production certificate fingerprint |
| `PLAY_UPLOAD_KEYSTORE_BASE64` | dedicated Play upload PKCS12 keystore |
| `PLAY_UPLOAD_KEYSTORE_PASSWORD` | Play upload keystore password |
| `PLAY_UPLOAD_KEY_ALIAS` | `olympus-play-upload` |
| `PLAY_UPLOAD_KEY_PASSWORD` | Play upload private-key password |
| `PLAY_UPLOAD_CERT_SHA256` | pinned Play upload certificate fingerprint |

Delete `github-secrets.txt` after the values are stored in GitHub and your password manager. Keep the PKCS12 backups offline/protected.

The GitHub release workflow rejects the old debug certificate and rejects a production certificate whose SHA-256 does not match `ANDROID_SIGNING_CERT_SHA256`. The Play workflow separately verifies `PLAY_UPLOAD_CERT_SHA256` and rejects using the production app-signing key as the upload key.

## 3. Build the Google Play bundle

GitHub Actions -> `Google Play AAB` -> `Run workflow`.

The workflow:

1. restores the Play upload key only inside the ephemeral runner;
2. runs `flutter analyze`;
3. runs the test suite;
4. builds a release APK and checks 16 KB page-size compatibility;
5. builds the release Android App Bundle;
6. uploads `OlympusView-GooglePlay.aab` as a workflow artifact;
7. removes the temporary signing files.

Do not upload the GitHub-release APK to Play. Upload the AAB produced by `Google Play AAB`.

## 4. Android configuration already prepared

The project currently uses:

```text
targetSdk 36
compileSdk 37
AGP 9.1.1
Gradle 9.3.1
Kotlin 2.4.20
JDK 17
NDK 28.2.13676358
```

CI also checks native libraries for 16 KB page-size compatibility.

Android permissions are scoped for current Play requirements:

- `NEARBY_WIFI_DEVICES` on Android 13+ with `neverForLocation`;
- `ACCESS_FINE_LOCATION` only through Android 12L / API 32 for legacy Wi-Fi APIs;
- no broad storage permission on Android 10+;
- `WRITE_EXTERNAL_STORAGE` only through Android 9 / API 28;
- downloaded photos use Android MediaStore on Android 10+;
- application backup is disabled because locally stored camera credentials are sensitive.

## 5. Privacy Policy

Use this public URL in Play Console after GitHub Pages deploys the merged documentation:

```text
https://dpolarov.github.io/olympus-view-and-delete/privacy.html
```

The same Privacy Policy is linked from the application's About dialog.

## 6. Data Safety — ZXing from 1.4.1

Starting with Android 1.4.1+25, the Play flavor uses the native local ZXing QR scanner. Mobile Scanner, ML Kit and their telemetry dependencies were removed. The dependency audit, APK/AAB inspection and physical network observations for the unchanged scanner code are recorded in [OFFLINE_QR_QA_RESULTS.md](OFFLINE_QR_QA_RESULTS.md) and [OFFLINE_QR_QA_EVIDENCE.md](OFFLINE_QR_QA_EVIDENCE.md). No external app telemetry was observed. Camera traffic is local HTTP and the Play build does not check GitHub for updates. The website and its analytics are separate.

For the Data Safety declaration, evaluate the actual versions on applicable Play tracks, including any older version with ML Kit, and the local exchange of file paths/commands with the user's own camera. The internal-only testing exemption applies only while the app is distributed exclusively there. Do not equate absence of telemetry with blanket proof of no data collection under Play definitions. Do not declare physical location collected merely because Android <= 12L requires a location permission for Wi-Fi APIs.

The previous Android version 1.4.0+24 used Google ML Kit through Mobile Scanner, which may send Google technical diagnostics, app/device/install identifiers, performance metrics and usage events. The [privacy policy](privacy.md) retains that historical disclosure. Review the current [Google Play Data Safety requirements](https://support.google.com/googleplay/android-developer/answer/10787469) before submitting the form.

## 7. App content declarations

Review these in Play Console -> Policy and programs -> App content:

- Privacy Policy: provide the URL above.
- Ads: Olympus View contains no advertising SDK; answer according to the shipped build.
- App access: no account/login is required, but a compatible physical camera and its Wi-Fi are needed for core transfer flows. Explain this to reviewers, provide clear connection instructions and a real-device demonstration; do not claim the full app is accessible without hardware.
- Target audience: choose the age groups the app is actually intended for. Do not select child age groups unless the app is intentionally designed for children and you are prepared to meet Families requirements.
- Content rating: complete the IARC questionnaire accurately.
- Data Safety: complete it using the ML Kit notes above and the behavior of all dependencies in the final AAB.
- Foreground service: declare `connectedDevice` for user-initiated camera Wi-Fi transfers, explain why interruption is undesirable, and provide a demonstration video showing start, notification/progress and completion. Verify that users can stop the transfer from the app or the download notification. The notification action cancels the existing queue rather than force-stopping the app; demonstrate it in the foreground-service video after verifying the new build. See https://support.google.com/googleplay/android-developer/answer/13392821.
- Personal accounts created after 2023-11-13: run a closed test with at least 12 continuously opted-in testers for 14 days before applying for production access. See https://support.google.com/googleplay/android-developer/answer/14151465.

## 8. Store listing materials

Prepare before production review:

- app name: `Camera WiFi Manager` (formerly Olympus View);
- short description;
- full description;
- 512x512 Play Store icon;
- feature graphic 1024x500;
- Android phone screenshots;
- support/contact email in the developer profile / store listing;
- privacy policy URL;
- category (Photography is the natural fit, but choose based on the final listing).

Be explicit in the listing that Olympus View is an **unofficial** application and is not affiliated with Olympus / OM System / OM Digital Solutions.

## 9. Versioning

The current Flutter version is read from `pubspec.yaml` in the form:

```text
version: major.minor.patch+versionCode
```

Every AAB uploaded to the same Play application must use a version code larger than every version code previously uploaded there.

Before the first Play production candidate, bump the version intentionally, for example:

```text
version: 1.4.0+24
```

Do not reuse a Play version code after it has been uploaded. Keep GitHub and Play on a shared monotonically increasing versionCode sequence; 24 is a candidate only if no higher code has been used. Synchronize all release records per AGENTS.md before tagging.

## 10. First Play Console upload

The app is free, without advertising or subscriptions. The owner has a new personal Play developer account; plan closed testing before production access.

The selected update model is store-managed updates for Play installs, and GitHub APK self-updates only for the GitHub flavor. No Play in-app update SDK is required. Do not enable external APK installation in the Play flavor.

For a new Play application:

1. Create the application in Play Console using the existing Android package ID `com.flynew.photomanager` unless you intentionally decide to start a different package identity.
2. Configure Play App Signing, choose to provide your own app-signing key, and securely upload `olympus-app-signing.p12` using the PEPK instructions shown by Play Console.
3. Register the separate `olympus-play-upload` certificate as the upload key.
4. Start with Internal testing.
5. Upload `OlympusView-GooglePlay.aab`.
6. Resolve all automated pre-launch / policy warnings.
7. Test install and core camera flows from the Play-delivered build.
8. Move to Closed/Open testing or Production when the Play build is verified.

## 11. Release checks before production

- `flutter analyze` is clean.
- all Flutter tests pass.
- Android APK/AAB builds pass on GitHub Actions.
- 16 KB page-size compatibility check passes.
- QR permission flow tested on Android 13+.
- camera reconnect tested on Android 13+.
- photo download tested on Android 10+ via MediaStore.
- Android 9 legacy storage permission path tested if Android 9 support matters.
- Privacy Policy URL is publicly reachable without login.
- Data Safety matches the actual final AAB and all bundled SDKs.
- Play pre-launch report has no blocking crash/ANR/accessibility issues.
