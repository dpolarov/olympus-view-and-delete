# Offline QR scanner — candidate for 1.4.1+25

The published 1.4.0+24 uses mobile_scanner/ML Kit. This branch removes it entirely and adds native ZXing Android Embedded 4.3.0 (Apache-2.0) via Gradle. ZXing's native capture Activity returns decoded text through a MethodChannel to the existing OIS1/OIS3/WIFI parser. No QR image files, logging of decoded text, or remote recognition are requested. Manual connection and history stay available. On Android the new Scan QR Code button opens a full-screen native scanner; other supported desktop/Web platforms retain manual Wi-Fi instructions. No iOS runner exists in this project.

## Gates before release

- Flutter analyze/test, Android APK/AAB, Windows/macOS/Web CI must pass. Lockfile stays synchronized. Verify resolved Play runtime dependency report contains ZXing and no ML Kit, Play services, Firebase or Android Datatransport. Check actual AAB manifest and remaining SDKs. No dependency guard can establish absence of all telemetry by itself.
- On the test tablet, upgrade using the existing app signing key. Do not remove installed data or regenerate keys. Check camera history and credentials remain.
- With Internet absent (and with ordinary Wi-Fi), scan OM-1 OIS3 QR; validate correct connection, gallery and downloads. If available, scan OIS1 from TG-6; otherwise mark not run. Existing parser tests cover OIS1/OIS3/WIFI; actual camera scans are mandatory for the changed capture path.
- Test back/cancel, unknown QR (no Wi-Fi change), permission denied and later granted, repeated scans, screen rotation, opening scanner after returning to app, manual connection and saved camera connection. Verify scanner releases camera before Wi-Fi connection and no QR payload/password is logged. Check accessibility and Android 16 layout where available.
- Inspect release-app network behavior on normal Internet-connected Wi-Fi, including first launch, opening scanner, valid/invalid QR, demo, About, saved connection, and gallery/download. Record destination domains and app UID; distinguish OS/Play Store traffic. Do not introduce proxies/CA into the normal app build. Review all resolved Android/Dart SDKs and any off-device transfers. Local camera HTTP is unchanged.
- Compare AAB and device-specific download sizes with 1.4.0; do not promise a reduction until measured.
- If approved, bump version to 1.4.1+25 (confirm Play versionCode 25 unused), update synchronized release records in all locales and update privacy policy for the new version while retaining the historical 1.4.0 ML Kit disclosure. Existing 1.4.0 remains on internal testing until replacement. Do not declare no collection prematurely: Data safety must reflect all relevant versions distributed on applicable tracks and actual dependencies. Internal-only releases are exempt from the Data safety form per Google; verify applicable tracks before submitting. Public website analytics is separate; in-app external website links should be checked.

References:
- https://github.com/journeyapps/zxing-android-embedded/tree/v4.3.0
- https://support.google.com/googleplay/android-developer/answer/10787469
