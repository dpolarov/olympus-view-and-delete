# Physical QA results — Camera WiFi Manager

Date: 2026-11-30 (Europe/Bratislava).
Tester: Codex; remote repository/CI inspection only.
Verdict: **BLOCKED — physical QA has not started.**

## Build and environment

- Reviewed branch: `prepare/google-play`, PR #42 (draft).
- Original head: `5fcc7b3c3aea6e77179b8890b1cec80df0e72651`.
- Import fix: `cf61a565fff76a48dc5eb784d56d08b4d45d0a7c`.
- Local checkout state: unknown; terminal could not start.
- APK SHA256 / signing certificate SHA256: NOT VERIFIED.
- Signed test APK: NOT BUILT in this session.
- Phone / Android API / available storage: NOT VERIFIED.
- OM-1 / TG-6 firmware and test cards: NOT VERIFIED.
- No ADB commands executed, no APK installed, no app data cleared, no photos deleted.
- No signing keys generated or changed. No release/tag created and no PR merged.

Local command execution failed before PowerShell started:
`helper_sandbox_lock_failed: lock sandbox bin dir C:\Users\us123\.codex\.sandbox-bin failed: SetNamedSecurityInfoW sandbox dir failed: 5`.
This blocks Flutter, ADB, local signing and Docker CLI access in this session. Docker was authorized by the owner but was not tested. Repair/restart the execution environment before resuming; do not bypass the sandbox or replace signing keys.

## Observed CI results for the original head

CI checked PR merge commit `c229c6db86f608f48ee3f1fe48260c08ce3804f6`.

| Check | Actual result | Evidence |
| --- | --- | --- |
| Flutter analyze | PASS | [Flutter CI](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46489186647) |
| Flutter tests | FAIL: 132 passed, 1 failed to compile | Same run, job 142097058588 |
| Android APK/AAB | SKIPPED after tests failed | Same run |
| Pages Web compile | FAIL: missing LocalizationsDelegate type | [Pages run](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46489186771) |
| Compliance job | SUCCESS, with 2 HIGH and 2 MEDIUM findings | [Compliance run](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46489186611) |

### CI-01 — missing Flutter import

Both failures report `lib/l10n/l10n.dart:8:6: Type 'LocalizationsDelegate' not found`.
Added `import 'package:flutter/widgets.dart';` in commit cf61a565.
Local dart format/analyze/tests could not run because of the environment blocker.
Post-fix CI has not yet been confirmed; do not treat the fix as a successful build.

### Compliance findings

- HIGH GOOGLE-MISSING-PRIVACY-POLICY: scanner reports no reference. The audit wrapper does write a privacy-policy.md URL; docs/GOOGLE_PLAY.md documents the same URL. Investigate scanner scope and verify the actual public page and About link. Play Console entry was not inspected.
- HIGH ANDROID-RUNTIME-PERMISSIONS at BackgroundDownloadService.kt:168: source inspection shows a checkSelfPermission guard in saveLegacy and a legacy-storage check in MainActivity. This is not a physical denial/retry test; scanner warning remains unresolved.
- MEDIUM FLUTTER-NO-IOS-RUNNER-FOUND: Android scope; not evidence of an Android failure.
- MEDIUM GOOGLE-12-TESTER-RULE: owner/account readiness check, not verified here.
- Manual audit checks remain open: review_notes, screenshots_match_build, privacy_labels_match_runtime.
- Artifact retention warning: repository caps retention at 1 day despite workflow requesting 14 days.

## Physical matrix

All results below refer to both requested cameras where applicable. BLOCKED means no physical test occurred, not that the app failed.

| Test ID | Status | Actual behavior / evidence |
| --- | --- | --- |
| A01 | BLOCKED | No device execution; environment blocker above. |
| A02 | BLOCKED | No device execution; environment blocker above. |
| A03 | BLOCKED | No device execution; environment blocker above. |
| A04 | BLOCKED | No device execution; environment blocker above. |
| S01 | BLOCKED | No device execution; environment blocker above. |
| S02 | BLOCKED | No device execution; environment blocker above. |
| S03 | BLOCKED | No device execution; environment blocker above. |
| S04 | BLOCKED | No device execution; environment blocker above. |
| D01 | BLOCKED | No device execution; environment blocker above. |
| D02 | BLOCKED | No device execution; environment blocker above. |
| D03 | BLOCKED | No device execution; environment blocker above. |
| D04 | BLOCKED | No device execution; environment blocker above. |
| D05 | BLOCKED | No device execution; environment blocker above. |
| D06 | BLOCKED | No device execution; environment blocker above. |
| D07 | BLOCKED | No device execution; environment blocker above. |
| D08 | BLOCKED | No device execution; environment blocker above. |
| D09 | BLOCKED | No device execution; environment blocker above. |
| D10 | BLOCKED | No device execution; environment blocker above. |
| D11 | BLOCKED | No device execution; environment blocker above. |
| D12 | BLOCKED | No device execution; environment blocker above. |
| D13 | BLOCKED | No device execution; environment blocker above. |
| D14 | BLOCKED | No device execution; environment blocker above. |
| D15 | BLOCKED | No device execution; environment blocker above. |
| D16 | BLOCKED | No device execution; environment blocker above. |
| L01 | BLOCKED | No device execution; environment blocker above. |
| P01 | BLOCKED | No device execution; environment blocker above. |
| P02 | BLOCKED | No device execution; environment blocker above. |
| P03 | BLOCKED | No device execution; environment blocker above. |
| P04 | BLOCKED | No device execution; environment blocker above. |
| P05 | BLOCKED | No device execution; environment blocker above. |
| P06 | BLOCKED | No device execution; environment blocker above. |

Totals: PASS=0, FAIL=0, BLOCKED=31, NOT RUN=0.

## Source-review risks requiring implementation and physical verification

These are static observations, not reproduced device defects:

1. Native queue restore/enqueue accepts stored items and starts pending work without verifying the connected camera in BackgroundDownloadService/MainActivity. Review the Dart caller and implement end-to-end camera identity validation before D09/D10 can pass. Never use a shared camera IP as proof of identity.
2. Native notification titles, completion messages and channel descriptions are hardcoded English in BackgroundDownloadService. Nine ARB locales do not establish complete localization; L01 remains blocked.
3. MediaStore pending entries are removed in exception handling, but process death does not run that handler. Verify cleanup/reconciliation after force-stop before claiming absence of orphaned partial files.
4. saveLegacy uses renameTo on the target filename; verify collision handling preserves earlier real files before using this path with existing photos.
5. Cancellation, immediate re-enqueue, password migration and large-file memory behavior remain unverified.

## Resume requirements

1. Restore terminal execution and inspect local AGENTS.md, working tree and branch before syncing remote changes.
2. Confirm current-head Flutter CI, Pages build and compliance findings. Run dart format and required checks.
3. Locate the existing production signing configuration without printing secrets. Build the GitHub flavor; verify certificate against the installed package before adb install -r. Never uninstall to bypass signature mismatch.
4. Record phone/API, camera firmware, test-card confirmation, APK and certificate hashes.
5. Execute PHYSICAL_QA_HANDOFF.md using disposable test captures; obtain explicit permission before deletion tests. Repeat affected tests after every fix.
6. Replace BLOCKED rows only with observed results and sanitized evidence. Keep this session's CI history distinct from later physical results.
