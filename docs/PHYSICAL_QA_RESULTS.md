# Physical QA results ? Camera WiFi Manager

## Session 2026-11-30 ? physical device available (in progress)

- Tester: Codex through USB ADB, with owner feedback.
- Source: `prepare/google-play`, initial HEAD `758ee8dfdae4501b2e2f8cfb339b16988a262fdd`; isolated worktree `C:/tmp/olympus_google_play`. Original dirty master checkout was preserved.
- Device: Lenovo TB132FU, Android 14 / API 34, 165 GiB available initially.
- Installed version before testing: 1.3.14+23, first installation 2026-08-16; no uninstall or data clear.
- Existing permanent signing certificate SHA-256: `0d4e347b38ed19a5152f165facc3ba479e29d8c3a61c38d810f938357ace2d25`. Verified on installed APK and locally built APK before `adb install -r`.
- Baseline APK SHA-256: `e86cfdcf839f224bd31269a538b47524dfdb4da4861a8d7ec11cce178762f580` (`758ee8d`, GitHub flavor, release 1.3.14+23).
- Artifacts and sanitized machine-readable probe results: `C:/tmp/olympus-physical-qa/`. Probe APKs use a separate Dart target but the existing package and certificate, preserving app data; restore the normal application APK after probes.
- No signing key generated or replaced. No photo deleted. No release/tag/merge performed.

### CI checked

For initial HEAD, all three latest PR checks completed successfully:

- [Flutter CI 46497736240](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46497736240): success.
- [Google Play compliance 46497736316](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46497736316): job success, but two HIGH findings still present in its report.
- [Pages 46497736270](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46497736270): success.

The compliance scanner searches source for `privacyPolicy|privacy-policy`; its wrapper's generated Markdown evidence was outside the scanner's source scope. The real About URL is now a named `privacyPolicyUrl` constant used by the app. The runtime-permission rule actually checks for a rationale function, not merely checkSelfPermission. A localized explanation and camera-permission retry UI are being added; do not treat a green job alone as policy approval. The deployed public policy still identifies Olympus View; this branch's policy already names Camera WiFi Manager and has not been published.

Local initial checks: analyze clean, 133 tests passed. After JPEG/migration regression tests: analyze clean, 139 tests passed. A first APK build failed because a concurrent Flutter test rewrote GeneratedPluginRegistrant during compilation; sequential rebuild succeeded. Future Flutter test/build commands are serialized.

### Reproduced defects and actual camera evidence

**QA-01 / P1 ? fresh OM-1 ORF previews rejected (owner report reproduced).**

The read-only signed hardware probe connected using the migrated saved camera password without QR or password entry. Camera identifies itself as OM-1; 12,299 files returned (gallery's RAW-filtered view showed 6,139). Camera firmware was not returned by get_caminfo; not verified.

For the newest two ORF files:

| Endpoint | HTTP | Received / Content-Length | Decode | Old validator |
| --- | --- | --- | --- | --- |
| thumbnail #1 | 200 | 7,523 / 7,523 | 160 x 120 | accepted |
| screennail #1 | 200 | 1,267,200 / 1,267,200 | 3200 x 2400 | rejected |
| resize #1 | 520 | 52 / 52 | error body | rejected |
| thumbnail #2 | 200 | 7,356 / 7,356 | 160 x 120 | accepted |
| screennail #2 | 200 | 1,165,312 / 1,165,312 | 3200 x 2400 | rejected |
| resize #2 | 520 | 52 / 52 | error body | rejected |

Evidence: sanitized `om1-probe-result.json`, observation at 20:20 UTC. No image content or credentials included. JPEG EOI was only searched within 66 bytes of EOF. Replacement parses segment boundaries, skips embedded EXIF thumbnails, handles entropy stuffing/restart markers and progressive scans, and permits camera padding after the real main-image EOI. Unit regressions pass; physical retest is pending.

**QA-02 / P0 risk ? restored native queue lacked camera identity.**

Source-confirmed; no wrong-camera file was downloaded during testing. The implementation now binds each item to a camera-network identity, validates before enqueue/resume and before each file, uses the verified Network for HTTP, and refuses unidentified legacy queues. Android redacts SSID/BSSID from getNetworkCapabilities: confirmed on this device. Identity confirmation therefore uses the exact SSID of the successful Android connection request associated with its bound Network; it never assumes the latest history entry or a shared camera IP proves identity. Physical same/different-camera retests pending.

**QA-03 / P1 risks ? partial files and cancellation/re-enqueue.**

Added reconciliation limited to this package's own IS_PENDING MediaStore entries in DCIM/OlympusView after process restart. Publication and cancellation are serialized. Cancelling removes the active deduplication key so an immediate re-enqueue is retained. Legacy background saves use a unique destination rather than replacing an existing real photo. Physical cancel/force-stop retests pending.

**QA-04 / P2 ? nine ARB files did not mean nine localized interfaces.**

The installed app visibly mixed Russian and English (Saved cameras, retry, date filter, previews). Moving live UI/queue/native notification strings into the nine catalogs. Complete screen-by-screen retest remains pending; do not mark L01 PASS from ARB coverage alone.

### Verified milestones through 21:00 UTC

Implementation commits pushed to PR #42: `5fa2fb2dc9299c9fe3ab0da07c49e0ef60e87c96`, then `ab1d482209b6` (merged permission correction). No release, tag or merge.

- Fresh ORF screennails physically retested after the JPEG fix: both complete, decoded at 3200 x 2400; resize endpoint still returns camera HTTP 520 and is no longer needed for these successful screennails.
- Real JPG downloaded: 8,949,005 bytes; JPEG decoder verifies 5184 x 3888. SHA-256 `99d2f07cf8a4041c9225b3b5908c1225860f4dcb26e3d7a29a02fe9368437798` matches an independent repeat read of the original camera file.
- Real ORF downloaded: 19,402,238 bytes. SHA-256 `1b81ea381a337ef9a4efaf2b55273cf588b87ef1148313cc07d7ef06a0c6e499` matches an independent repeat read. No original photo was modified.
- Two MOV files downloaded at exactly 671,065,088 and 446,794,752 bytes. The larger one probes as 3840 x 2160 H.264, duration 26.5265 seconds, and a complete FFmpeg video decode exited 0. A QT chapter-reference warning was emitted; no video decoding errors occurred. No individual video over 1 GiB exists in the enumerated OM-1 library, so that threshold remains untested.
- Cancelling an active 671 MB MOV after 300 ms stopped the worker and removed waiting work; no partial QA file remained. Previously completed JPG/ORF copies remained intact.
- Force-stop created a hidden pending fragment (4,729,029 bytes). Initial reconciliation did not remove it. Adding include-pending to the MediaStore query fixed the reproduced problem; after cold restart the fragment disappeared and all completed copies remained.
- Same-camera restore: pending=2, resumed=2, done=2, failed=0. Repeated after explicit re-download of already completed files using unique request IDs; again restored=2, done=2, failed=0. PSS observed around 145?153 MiB while transferring hundreds of MiB. Transfers also continued with the screen off; a timed 3?5 minute screen-off scenario is still pending.
- Credential device test: created an explicitly disposable fixture, replaced password and PIN, loaded exactly one updated entry and removed only that fixture. Saved real camera count stayed 2. Self-inspection inside the permanently signed QA target returned: legacy history key removed=true; vault contains only ciphertext=true; test secret absent from private preferences=true. Only booleans were exported, never XML, credentials or ciphertext. This supersedes the earlier run-as blocker for this specific self-inspection; the release package remains non-debuggable.
- A 200% text widget test reproduced 10-pixel vertical overflow in demo cards in all nine locales. Card height now scales with text; all nine checks pass.
- Current local analyze is clean and 154 Flutter tests pass. Android notification XML is generated from ARB and checked in CI.

**Bulk queue is not yet a PASS.** Native stress used overlapping enqueues of 10, 20 and 5 repeated JPG jobs; total correctly stayed 20. First run: 6 completed, 1 failed, 13 recoverable. Android's system log records Wi-Fi Settings and a new connection to the same camera at the interruption; the app correctly refused to assume a new Network handle proved the old identity. Explicit reconnect resumed all 13 pending files with 0 further failures. Second 20-file run also paused (2 completed, 1 failed, 17 recoverable); the exact cause of that second handover is not established. Do not claim a stable 20-file success from deduplication alone. Owner asked to continue through the normal application and let it connect to Wi-Fi; automated probe launches were stopped at that point.

**Merged-permission defect:** `aapt dump permissions` on the actual 5fa2fb2 Play APK exposed unrestricted ACCESS_COARSE_LOCATION and WRITE_SETTINGS contributed by wifi_iot. ab1d482 limits coarse location through API 32, removes WRITE_SETTINGS and strengthens both existing Android/Play workflow checks. A rebuilt merged APK must be checked before P02 passes. This was not visible from the app's primary manifest alone.

CI for 5fa2fb2: [quality and build run](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46511039769), [compliance](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46511039883), [Pages](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46511039773). Quality and Pages passed; Android/desktop builds were still running when last checked. Compliance code findings are now only the two MEDIUM reminders (no iOS Runner in this Android submission, and the 12-tester account rule); both former HIGH code findings disappeared. Generic future regulatory-deadline listings in that tool's output are not project-specific code findings. Manual account/listing attestations remain open.

TG-6: owner confirmed unavailable. Owner then re-enabled OM-1 and explicitly requested OM-1 first. Firmware still not verified. Release suitability is not established.

### Matrix status (in progress)

- S01: PASS for in-place certificate-compatible update, retained saved cameras and functional migrated OM-1 password (real reconnection, no re-entry). TG-6 reconnection still pending.
- S02: earlier run-as attempt BLOCKED (subsequent safe self-inspection is recorded above): `adb shell run-as com.flynew.photomanager id` returns `package not debuggable`. No data access workaround or debuggable replacement of the user's app used. Failed-write/retry/PIN migration are covered by unit tests, not claimed as physical Keystore inspection.
- A04: OM-1 saved reconnection observed; full both-camera restart scenario pending.
- All remaining handoff cases: NOT RUN or awaiting retest. Final per-case matrix and totals will be recorded after device runs.

Verdict: **IN PROGRESS ? physical QA is not complete.**

---

## Historical report from the previous session (terminal unavailable)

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

## 2026-11-30 — owner physical retest: gallery regression

Evidence: owner-provided in-app diagnostic report, local time 23:59 CET; no direct ADB execution by this session. Lenovo TB132FU, Android 14/API 34, app 1.3.14+23, github release, base commit fabcf0a, Flutter 3.47.5, build UTC 22:51:33. Installed update retained first-install timestamp and 160 download-history entries. Owner reports QR connection and gallery loading work; the report shows camera IP 192.168.0.10, device IP 192.168.0.5, one saved OM-1. SSID is redacted by Android. Firmware not verified.

- PASS (observed scenario): new gallery images load; 96 thumbnail HTTP attempts, 96 JPEG accepted, 40 memory-cache hits, zero disk errors and zero dropped-offscreen requests. Recent screennail responses HTTP 200 with matching body/content lengths.
- PASS (observed requests): four full-screen screennail requests HTTP 200, valid JPEG, lengths match; owner reports previews load.
- At report capture active=0, queued=0, waiting for disk=0, pause count=1. Last pause event is full preview, not lifecycle. Returning from preview and confirming pause release remains unverified.
- Root cause not isolated: RAW grid switched from resize to screennail and transient inactive focus pause changed in the same commit. Earlier OM-1 probe demonstrated resize HTTP 520. No claim that either change alone fixes the regression.
- CI for fabcf0a: [Flutter CI](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46531109454), [compliance](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46531109391), [Pages](https://github.com/dpolarov/olympus-view-and-delete/actions/runs/46531109355): all success. This is not a full release sign-off.
- Pending: gallery after closing preview, reconnect after camera/app restart, disk-cache hits on repeat visits, TG-6 compatibility, remaining queue and other physical tests. Do not clear existing data or delete photos without permission.

## 2026-12-01 — independent OM-1 regression retest (owner archive)

Source: retest-2026-12-01/QA_REPORT.md supplied by owner, installed production-signed github APK 4948784, 1.3.14+23, Lenovo TB132FU / Android 14. APK hash matched local file; firmware not verified. 6 PASS, 0 FAIL, 5 PARTIAL across R01–R11. No code change by external QA agent.
- DEF-02 R01–R03 PASS: both interrupted/pending MOVs recovered (including force-stop); completed RAW not duplicated; video SHA-256 and decoding verified in R01. Cancellation active/recoverable left pending=0.
- DEF-03 R06 PASS for tested Wi-Fi-off conditions; disconnected detected within 7.6 s including polling. Ordinary Wi-Fi network not independently tested.
- DEF-04 R04/R05 PARTIAL: new JPG screennail requests succeeded, queue drained, disk hits observed; primary endpoint failure and fallback not physically reproduced.
- DEF-01 R07 PARTIAL: explicit offline error and Retry, natural card/list-read error with camera reachable did not recur.
- R08/R09 PASS: 129/129 combined jobs, 84 files published during 306.78 s screen-off, service/PID retained; final pending=0.
- R10 PARTIAL: nine locales and 200% orientation checks, natural list-error string not physically observed. R11 PARTIAL: cancellation safe, confirmation while active not attempted because no permitted disposable image. R12 NOT RUN; Play BLOCKED; >1 GB video/audio cue NOT RUN. No full release sign-off.

Follow-up b66e310: fixes unawaited_futures analyzer lint; tests alternate endpoint using MockClient and confirmed deletion during injected Dart queue. Analyze and test job passed in run 46663373802; Android builds not yet complete when checked. Final plan: PHYSICAL_QA_FINAL.md. No claim of new physical results.

## 2026-12-01 — final physical QA for the 1.4.0 release candidate

Owner-provided final QA report and JSON: both locally signed github and play APKs 1.3.14+23, commit 3cd1b0b, Lenovo TB132FU Android 14/API 34, OM-1. F01 PARTIAL; F02/F04/F05 PASS; F03 physical NOT RUN (four mocked fallback tests PASS). All CI workflows for 3cd1b0b passed.
- F01: three reconnects retained date, filters, list and scroll positions; explicit Refresh re-read 12,298 files. Twelve failed tiles recovered after a second Retry. Same defect reproduced on Play; route appeared after first Retry but UI remained disconnected; precise cause unknown. Workaround: Retry again. Do not mark first-attempt reconnect PASS.
- F02: both confirmed deletion paths blocked during active native MOV download. After completion, three owner-authorized test files deleted (one single, two bulk); other authorized files retained. No unauthorized deletion reported.
- F03: no successful physical fallback while the camera was available; all four MockClient cases passed.
- F04: local play APK installed over github with identical permanent certificate; saved camera, history and original install date retained. External updater disabled, REQUEST_INSTALL_PACKAGES absent. Twelve JPG/ORF originals and a 671,065,088-byte MOV verified; cancellation left no pending row, interrupted queue resumed and MOV hash matched reference. Demo and privacy page worked. This is not a Play-delivered installation test.
- F05: both flavors opened JPG/ORF/MOV previews and saved originals; no pending downloads or app entries in checked crash buffer. Final device left on Play flavor; 414 history entries, one saved OM-1. No source changes by QA agent.
- Release decision: proceed to Internal testing with known second-Retry limitation. The version-only 1.4.0+24 candidate requires a short smoke and CI; verify versionCode availability in Play Console before upload. Physical TG-6, second-camera protection, >1 GB MOV and natural card-read/fallback failure remain open, not release claims.
