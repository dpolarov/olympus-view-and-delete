# Google Play compliance gate

Upstream: https://github.com/mjmirza/app-store-compliance (OpenRoots ORA 2.3).
Pinned revision: ea03f4bf8e21e78c9a2e554e7630a1ab3302fbfd.
The scanner is fetched in an isolated temporary directory, not vendored into the application or installed globally. Run `bash scripts/check_store_compliance.sh` from a committed checkout, or inspect the Google Play compliance workflow artifact. The script audits a committed source snapshot excluding the separate GitHub-only Android manifest and Apple desktop targets. The merged Play APK permission checks remain required.

Manual readiness is recorded in .app-review-readiness.json. Unknown checks remain todo. Before production submission, validate these on the exact build, update the date and version, and enable strict readiness. The app uses local camera HTTP (restricted to the camera IP), no developer backend, no login, no payments. Review local Wi-Fi credential storage, ML Kit telemetry, Data Safety, FGS declaration and device tests. A clean static scan is not store approval.

Audit scope: Android app runtime source only. The first audit falsely flagged restricted permission names in .github/workflows/play-build.yml (the workflow rejects these permissions). Website tracking is a separate website audit, not an Android SDK finding. Exclude CI, documentation, tests and website from the scanner snapshot; keep merged APK checks and review website consent independently. Do not use the guard override.
