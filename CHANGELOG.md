# Changelog

## [1.4.7] - 2027-01-01

### Changed
- Camera WiFi Manager is now on [Google Play](https://play.google.com/store/apps/details?id=com.flynew.photomanager). The website and README include a download link and QR code.
- Version **1.4.7+31**. Camera operations and permissions are unchanged.

## [1.4.6] - 2026-12-17

### Added
- Added offline Help and FAQ, camera connection guidance, and in-app privacy policy.
- Help is localized in all ten interface languages; the complete existing English privacy policy is bundled for offline reading, with an optional online link.
- Version **1.4.6+30**; no new dependencies or permissions.

## [1.4.5] - 2026-12-15

### Changed
- Improved Demo Mode with swipeable previews, grid/list views and RAW/JPG/date filters.
- Fixed home status messages when switching languages.
- Added guidance and connection actions when no cameras are saved.
- Version **1.4.5+29**; no new dependencies or permissions.

## [1.4.4] - 2026-12-11

### Added
- Added Simplified Chinese (简体中文) interface and Android notification translations.
- Select Chinese in the language menu or follow the device language.
- Translation contributed by @yoruuuchan (PR #46).
- Version **1.4.4+28**; package ID, permissions and signing keys unchanged.

## [1.4.3] - 2026-12-02

### Added
- Cancel the entire camera download queue directly from the Android foreground notification, using the existing cancellation path. The action is localized in all nine languages.
- Includes the offline ZXing scanner and new launcher artwork from 1.4.1 and 1.4.2.
- Version **1.4.3+27**; no new dependencies or permissions; package ID and signing keys unchanged.

## [1.4.2] - 2026-12-02

### Changed
- New Camera WiFi Manager icon for Android and the Web app, using the approved camera, Wi-Fi and photo artwork.
- Updated Android regular, round and adaptive launcher resources. Windows and macOS icons are unchanged.
- Includes all 1.4.1 improvements, including local ZXing QR recognition without ML Kit.
- Version **1.4.2+26**; package ID and signing keys unchanged.

## [1.4.1] - 2026-12-02

### Changed
- Replaced Android QR scanning with local ZXing; removed Mobile Scanner and Google ML Kit, including its telemetry dependencies.
- QR scanning works without Internet access; saved camera connections, credentials and download history are preserved.
- Smaller Android APK and AAB; no external app telemetry was observed in the tested Play release sessions.

### Verification
- OM-1 physical QA on the same ZXing code: 14 of 17 scenarios passed; three not run (unrelated QR, standard WIFI QR, manual connection). Offline QR, local connection, JPG/ORF downloads and existing credentials/history passed. 169 automated tests passed. No external app telemetry observed during the tested Play sessions; the LAN exchange and track coverage still need consideration in Data Safety.
- Compared local Play release artifacts: APK 74.46 → 58.17 MB (-21.9%); AAB 65.98 → 56.81 MB (-13.9%). Actual Play delivery size varies by device.
- Version **1.4.1+25**; package ID and signing keys unchanged.

## [1.4.0] - 2026-12-01

This release includes the previously prepared v1.3.14 changes and the Android/Google Play readiness improvements. Camera WiFi Manager is the new name; the package and permanent production signing identity are unchanged.

### Added and improved
- Refreshed graphite interface, compact gallery controls and offline demo mode.
- One Android FIFO download queue for viewer and gallery, background progress, cancellation and completion notification; interrupted jobs can be resumed on the original camera.
- Encrypted saved camera credentials on Android, safer file deletion and validated downloads.
- Improved JPG/RAW/video previews, bounded fallback requests and persistent caching; same-camera reconnect retains gallery position and filters.
- Clearer connection and file-list errors, nine interface languages and a separate Play build without external updates.

### Details
- Android shares one persistent native queue between full-screen and bulk downloads, deduplicates active requests, streams files to storage, and retains interrupted jobs for manual Resume after reconnecting to the original camera. Completed files are not repeated automatically; an interrupted file may restart from the beginning. Explicit cancellation removes unfinished work and partial files. Non-Android platforms retain the in-process queue.
- Single and bulk deletion are blocked during active downloads. Camera credentials migrate to Android Keystore-backed encrypted storage. The existing production certificate is preserved.
- JPG and RAW grid previews prefer screennail with thumbnail fallback; timed-out requests are aborted. Same-camera reconnect preserves a completely loaded gallery; manual Refresh reads the camera again. File-list errors are distinct from a genuinely empty card.
- Separate Google Play flavor, narrower Android permissions, offline demo, privacy policy and diagnostics for downloads and previews. Google Play distribution will begin with internal testing; this release does not imply store approval.
- Nine locales: English, Russian, Ukrainian, German, French, Polish, Czech, Slovak and Japanese.

### Verification and known limitations
- OM-1 physical QA on the preceding 1.3.14+23 build (same application logic): both Android flavors, large video recovery, background queue, gallery retention and deletion safeguards passed the tested scenarios. Known issue: reconnecting may occasionally require a second Retry. Physical successful thumbnail fallback, video over 1 GB, and the TG-6/cross-camera regression remain unverified in this cycle; mocked fallback tests passed.
- Version: **1.4.0+24**. Direct APK users on v1.3.6 or newer retain normal update compatibility. Play uploads require the separate upload key and enrollment with the existing production app-signing key.

## [1.3.14] - 2026-11-03

### Added
- **FIFO download queue in full-screen photo preview**: tapping Download for another file no longer cancels an unfinished transfer. Every newly requested file is added to the same sequential queue in the order selected.
- **Downloads survive swiping and leaving the preview screen** as long as the application process remains running. Repeated taps on a file already in progress or waiting do not add duplicates.
- **Queue-wide progress indicator** on both the photo preview and gallery home screen: finished / total files, remaining count, active filename, and failed-file count with a progress bar. Progress is based on completed files, not transferred bytes.
- **Android completion sound**: the phone's default notification tone plays once when the entire preview download queue finishes, respecting device sound settings. No per-file sound and no sound on other platforms.

### Fixed
- Queued downloads continue after an individual file fails; failures are displayed and failed files can be requested again.
- Downloaded markers update when queued transfers finish, including after returning to the main gallery.

### Changed
- **Camera-shell interface refresh**: replace the old purple/navy UI with a coherent dark graphite Material 3 theme, coral primary actions, restrained sage success markers, and near-black photo viewing canvas.
- **Cleaner camera gallery controls**: compact overflow toolbar for view mode, RAW/JPG filters, language and selection utilities; simpler selection actions, responsive thumbnail grid, and restyled date filter, dialogs and download progress.

### Notes
- The preview queue is app-scoped, not a persistent Android background service: force-closing the app can interrupt pending transfers. Existing Android batch-background downloads are separate.
- Version set to **1.3.14+23**.
- Direct APK users on **v1.3.6 or newer** can update normally through the built-in updater, using the existing production signing identity.

## [1.3.13] - 2026-09-28

This is the first public release after **v1.3.11**. It includes the v1.3.12 development changes plus the video preview/download fixes completed for v1.3.13.

### Added
- **Camera video files are fully integrated into the gallery**: MOV, MP4, M4V, AVI, MTS, and M2TS remain visible independently of the RAW/JPG still-photo filter.
- **Higher-quality video previews**: movie grid tiles use the camera's `get_screennail.cgi` JPEG first-frame preview instead of stretching the small thumbnail whenever possible.
- **Persistent video-preview caching**: both the normal screennail path and the low-resolution `get_thumbnail.cgi` fallback are stored in the persistent preview cache, so video previews are not downloaded again on every gallery visit.

### Fixed
- **Camera Wi-Fi background/resume handling**: gallery preview traffic pauses when Olympus View leaves the foreground and resumes only after the saved camera Wi-Fi and camera endpoint are available again, preventing broken preview tiles when Android switches networks.
- Preview requests interrupted by a Wi-Fi change are retained for retry instead of becoming permanent broken-image results.
- Successfully loaded gallery previews are persisted to disk before the load is considered complete, so cached previews remain available after leaving the camera network.
- **Android video downloads** now use `MediaStore.Video` with the correct video MIME type in both foreground and background download paths instead of being stored as generic files.
- **Downloaded-video green markers** are now reliable: download-history writes are committed synchronously before the Android background worker finishes, and the UI performs a final history refresh after completion so the last successful file is also marked.

### Changed
- Increased the persistent image-preview disk cache from **150 to 1000 entries**.
- Updated the build stack to **Flutter 3.47.5 / Dart 3.13**, **Gradle 9.3.1**, **Android Gradle Plugin 9.1.1**, **Kotlin 2.4.20**, **Java/Kotlin 17**, and **compileSdk 37** while keeping targetSdk 36.
- Updated direct Flutter/Dart dependencies to current compatible stable versions and refreshed the dependency lock.
- CI validates analyze/tests, Android APK/AAB, Windows, Web, packaged Dart AOT metadata, Android 16 KB page-size compatibility, and Play-flavor policy checks.
- Version set to **1.3.13+22**.
- Users already on **v1.3.6 or newer** can install this release as a normal in-app update using the existing permanent production signing identity.

## [1.3.12] - 2026-09-28

### Added
- **Video files are visible in the gallery** independently of the RAW/JPG still-photo filter. Olympus View recognizes MOV, MP4, M4V, AVI, MTS, and M2TS camera files.

### Fixed
- **Camera Wi-Fi background/resume handling**: gallery preview traffic pauses when Olympus View leaves the foreground and resumes only after the saved camera Wi-Fi and camera endpoint are available again, preventing broken preview tiles when Android switches networks.
- Preview requests interrupted by a Wi-Fi change are retained for retry instead of becoming permanent broken-image results.
- Successfully loaded gallery previews are persisted to disk before the load is considered complete, so cached previews remain available after leaving the camera network.

### Changed
- Increased the persistent image-preview disk cache from **150 to 1000 entries**.
- Updated the build stack to **Flutter 3.47.5 / Dart 3.13**, **Gradle 8.14**, **Android Gradle Plugin 8.11.1**, **Kotlin 2.2.20**, **Java/Kotlin 17**, and **compileSdk 37** while keeping targetSdk 36.
- Updated all direct Flutter/Dart dependencies to current compatible stable versions and refreshed the complete dependency lock with `flutter pub upgrade --major-versions`.
- CI validates analyze/tests, Android APK/AAB, Windows, Web, packaged Dart AOT metadata, Android 16 KB page-size compatibility, and Play-flavor policy checks on the upgraded stack.
- Version set to **1.3.12+21**.
- Users already on **v1.3.6 or newer** can install this release as a normal in-app update using the existing permanent production signing identity.

## [1.3.11] - 2026-09-20

### Fixed
- **OM-1 gallery preview compatibility**: v1.3.10 requested `get_resizeimg.cgi?size=480`, but the OM-1 command list supports resize sizes 1024, 1600, 1920, and 2048. Large grid tiles now request the supported `get_resizeimg.cgi?size=1024` preview and fall back to `get_thumbnail.cgi` if it cannot be loaded.
- Grid preview cache keys now use `grid1024`, so old 160×120 thumbnails and failed/obsolete 480-preview cache entries are not reused after updating.
- **Faster full-screen previews**: the viewer now prefers `get_screennail.cgi` and falls back to `get_resizeimg.cgi?size=1920` if screennail is unavailable. On the tested OM-1 this substantially reduces preview latency while retaining high resolution.
- The compact 72×72 list view continues to use the small `get_thumbnail.cgi` endpoint to avoid unnecessary Wi-Fi traffic.

### Changed
- Version set to **1.3.11+20**.
- Users already on **v1.3.6 or newer** can install this release as a normal in-app update using the existing permanent production signing identity.

## [1.3.10] - 2026-09-20

### Changed
- **In-app About changelog** now shows the actual recent release changes instead of the old generic feature list. It includes the Android RAW/ORF/DNG download fix, the persistent **RAW only / JPG only / RAW + JPG** filter, restored filter choice across app launches, and the gallery thumbnail-quality improvement.
- The About changelog is localized for English, Russian, and Ukrainian and is now part of the release checklist so it must stay synchronized with `CHANGELOG.md`, the website, GitHub Release notes, and `docs/llms.txt`.
- **Higher-quality gallery thumbnails**: large grid tiles now request the camera's `get_resizeimg.cgi` 480 px image first instead of stretching the much smaller `get_thumbnail.cgi` image. The small thumbnail endpoint remains as a fallback if the resize request fails.
- Grid preview cache keys are versioned separately (`grid480`) so devices do not keep reusing older low-resolution cached thumbnails after updating.
- Gallery images use high-quality Flutter filtering when scaling the 480 px preview into the grid tile.
- Version set to **1.3.10+19**.
- Users already on **v1.3.6 or newer** can install this release as a normal in-app update using the existing permanent production signing identity.

## [1.3.9] - 2026-09-19

### Added
- **Persistent three-state file type filter**: the gallery can now show **RAW only**, **JPG only**, or **RAW + JPG** instead of the previous two-state RAW toggle.
- RAW mode includes `.ORF`, `.DNG`, and `.RAW`; JPG mode includes `.JPG` and `.JPEG`.
- The selected file type mode is saved in `SharedPreferences` and restored on the next app launch. Existing installs with no saved value default to **JPG only**, matching the previous behavior.
- Added regression tests for file-extension filtering and persisted filter restoration.

### Changed
- Version set to **1.3.9+18**.
- Users already on **v1.3.6 or newer** can install this release as a normal in-app update using the existing permanent production signing identity.

## [1.3.8] - 2026-09-19

### Fixed
- **Android RAW downloads to DCIM**: Olympus `.ORF`, Adobe `.DNG`, and generic `.RAW` files are now stored through `MediaStore.Images` instead of `MediaStore.Files`, allowing Android 10+ to save them into `DCIM/OlympusView` just like JPEG files.
- The same RAW MediaStore routing is used by both foreground and background downloads.
- A RAW file is marked as downloaded only after the save completes successfully, so the existing green downloaded marker stays consistent with files actually written to the device.

### Changed
- Version set to **1.3.8+17**.
- This is a normal in-app update for users already on **1.3.6 or newer** and uses the existing permanent production signing identity.

## [1.3.7] - 2026-08-27

### Android signing compatibility
- Users already on **1.3.6 or newer** can update normally. Users on **v1.3.5 or older** still need the one-time uninstall/reinstall introduced by v1.3.6 because those older APKs were signed with the temporary legacy certificate.

### Added
- **On-device camera integration tests** with an in-process fake Olympus camera over real TCP sockets. The new suite covers gallery/preview browsing, real filesystem cache persistence, thumbnail concurrency, HTTP failures and camera disconnects/truncated transfers.
- **Failure-path cache tests** verify that HTTP 500 responses, non-JPEG bodies and truncated JPEG transfers never enter the thumbnail or full-screen preview caches.

### Changed
- Thumbnail loading now completes its disk-cache lookup before consuming a camera-network slot or starting an HTTP request, preventing cache hits from starving real camera transfers.
- Full-screen preview evicts frames outside the configured neighbor window immediately while paging, keeping memory bounded even when the user swipes faster than preloading can finish.
- Version set to **1.3.7+16**.

### Fixed
- Fixed a thumbnail fetch race where network work could start before the disk-cache lookup resolved, wasting limited camera connections and delaying visible images.
- Fixed unbounded growth of the in-memory full-screen preview cache during rapid paging.
- `CameraApi.downloadFile` now rejects non-200 responses instead of saving an HTTP error body as if it were the requested photo/video.
- Failed or interrupted camera transfers are no longer allowed to poison persistent image caches.

## [1.3.6] - 2026-08-16

### Important — one-time reinstall for 1.3.5 and older
- **Android signing certificate changed** from the temporary legacy debug certificate to the permanent production app-signing certificate. Android cannot update across unrelated signing certificates, so users of **1.3.5 and older must uninstall Olympus View and install 1.3.6 once**. Future GitHub APK updates will then work normally without another reinstall.
- Uninstalling the old build clears Olympus View's local settings and downloaded-file marker history. It does **not** delete photos already saved on the phone or files on the camera.

### Added
- **Visible app-update progress**: the GitHub build shows APK bytes/total and percent directly in Olympus View instead of disappearing into an opaque background download.
- **Update network status and recovery**: paused downloads clearly show when Android is waiting for internet; failed downloads can be retried and active downloads can be cancelled.
- **Install from inside the app**: when the APK reaches `DownloadManager.STATUS_SUCCESSFUL`, Olympus View opens the Android installer and also keeps an **Install** button available as a fallback even when notifications are disabled.
- **Select downloaded files**: selection mode now has a green `download_done` action that selects every currently visible file carrying the persistent green downloaded marker, making it easy to delete already-copied files from the camera.
- **Production signing setup tool**: `scripts/generate_android_signing_keys.ps1` generates a long-lived production app-signing key plus a separate Google Play upload key and prepares the required GitHub Actions secret values locally.

### Changed
- Camera auto-connect is suppressed while an application update is downloading so connecting to a camera Wi-Fi network without internet cannot silently stall the APK download.
- Notification permission is no longer required to start an app update; in-app progress and installation controls remain available without notifications.
- GitHub release builds now require an explicit production keystore and refuse the legacy debug certificate. The release workflow verifies the production certificate SHA-256 stored in GitHub Secrets.
- Google Play AAB builds use and verify a **separate upload key**. The production app-signing key is intended to be supplied to Play App Signing so GitHub and Play installations share the same final signing identity.
- Version set to **1.3.6+15**.

### Fixed
- Starting an in-app update no longer leaves the user with no visible indication of whether the APK is downloading, paused, failed or ready to install.
- Auto-connecting to the camera can no longer steal internet connectivity while an APK update is active.

## [1.3.5] - 2026-08-16

### Added
- **Updater end-to-end test release**: a normal public GitHub release so installed `1.3.4+13` GitHub builds can exercise the complete in-app update path against a real newer version.
- **Updater regression tests** cover numeric version comparison, `1.3.2 -> 1.3.4`, same-version rejection, exact `OlympusView-Android.apk` asset selection, missing-APK rejection and release-note normalization.

### Changed
- Version bumped to **1.3.5+14**. Application behavior is otherwise the same as 1.3.4; this release exists primarily to verify download and installation through the built-in GitHub updater.

## [1.3.4] - 2026-08-16

### Added
- **GitHub APK auto-update**: the direct Android build checks the latest GitHub release at startup, can download a newer APK in the background and shows an install-ready notification. The Google Play flavor explicitly disables external APK updates.
- **Persistent downloaded-file markers**: successfully downloaded camera files are remembered by camera path, size and FAT timestamp and remain highlighted after app restarts and normal app updates.
- **Android background camera downloads**: selected files can continue downloading through a `connectedDevice` foreground service while Olympus View is backgrounded or the screen is off, with progress and completion notifications.
- **Runtime diagnostics**: four-finger gesture, long-press About entry and a visible Debug information fallback open a diagnostics screen with installed version/build, embedded build metadata, device/ABI, display/memory/storage, active network, camera endpoint, permissions and download state without exposing saved Wi-Fi passwords.

### Changed
- Full-screen camera traffic now prioritizes the **visible preview first**, an active file download second, and neighboring preview preloads last; gallery thumbnail network work pauses while the viewer is open.
- Neighbor previews preload in controlled **right/left pairs**: `(+1, -1)`, then `(+2, -2)`, then `(+3, -3)`, with at most two parallel camera requests per pair and preloading paused during foreground/background downloads.
- About reads the installed Android package version/build at runtime instead of relying on a duplicated Dart constant.
- Android distribution is split into `github` and `play` flavors so the GitHub APK can self-update while the Play build does not request `REQUEST_INSTALL_PACKAGES`.
- Android `versionName` and `versionCode` come directly from the Flutter Gradle plugin.
- Local release builds now clean stale Flutter/Android artifacts, embed build time/Git commit/Flutter version and strictly verify packaged Dart AOT metadata; `install.cmd` force-stops the old process, verifies the installed version and starts a fresh process after replacement.
- Version set to **1.3.4+13**.

### Fixed
- Downloading while the current preview is still loading no longer leaves the preview spinner stuck; downloaded JPEG bytes can immediately satisfy the preview.
- Full-screen preview now shows the green downloaded marker for files already present in persistent download history.
- Diagnostics navigation is deferred through the root navigator and raw-pointer handling makes the multi-touch/About entry deterministic on devices that coalesce or reserve gestures.
- Release builds no longer risk packaging stale `libapp.so` from a previous build; CI/local metadata verification rejects mismatched AOT output.
- Latest Android CI passes analyzer, the full test suite, release APK/AAB builds, package-version verification, Dart AOT metadata verification, Play-flavor policy validation and 16 KB page-size compatibility.

## [1.3.2] - 2026-08-15

### Added
- **Android APK + AAB CI builds** with `flutter analyze`, the full test suite, release APK compilation and App Bundle compilation.
- **16 KB page-size compatibility check** for the Android 64-bit ABIs (`arm64-v8a` and `x86_64`) required by modern Google Play / Android devices.
- **Safe signed-release workflow**: GitHub Actions restores the signing keystore only at build time, verifies its certificate SHA-256, builds APK/AAB and removes signing material afterwards.
- **Modern Android storage integration**: downloaded photos are saved through `MediaStore` into `DCIM/OlympusView` on Android 10+ so broad storage access is no longer required.
- **Android 13+ Wi-Fi permission handling** using `NEARBY_WIFI_DEVICES`; legacy fine-location access is limited to Android 12L and older where required by the Wi-Fi APIs.
- **Android launcher/adaptive icon** based on the existing Olympus View camera mark.
- Google Play preparation documentation, Android signing documentation and release checks.

### Changed
- Version bumped to **1.3.2+6**.
- Android build stack aligned to **compileSdk/targetSdk 36**, **AGP 8.10.1**, **Gradle 8.11.1** and **JDK 17**, with plugin versions defined in one place.
- `mobile_scanner` updated to **6.0.11**, bringing newer CameraX / bundled ML Kit Android components and 16 KB-compatible 64-bit native libraries.
- Android release builds no longer silently fall back to a debug signing key unless explicitly enabled for non-publishing CI validation.
- CI is currently focused on Android; Windows/Web build refinements are deferred to a later pass.
- Removed tracked local Android build state (`android/local.properties`, `.gradle` cache and stale generated plugin registrant) from the repository.

### Fixed
- Release APK and AAB now build successfully in GitHub Actions.
- Fixed the 16 KB checker so it validates ELF `LOAD` segment alignment correctly and follows Android's 64-bit ABI verification scope.
- Fixed Android photo saving under scoped storage on recent Android versions.
- Fixed stale Android plugin registration that referenced removed dependencies.
- Fixed multiple analyzer/lint issues so the quality gate passes cleanly.

## [1.3.1] - 2026-05-29

### Added
- **In-app language selection**: a language picker in the app bar lets you switch the UI between System, English, Русский and Українська at runtime; the choice is persisted across launches (`LocaleController` + `SharedPreferences`) and drives `MaterialApp.locale`

## [1.3.0] - 2026-05-29

### Added
- **Unified logging** (`AppLogger`): cross-platform logger built on `dart:developer` with `debug/info/warning/error` levels; release builds suppress logs below `warning`
- **Centralised service tuning** (`lib/services/service_config.dart`): named constants for network timeouts, cache/memory limits, connection-history size and preview resolution (no Flutter UI dependency)
- **In-memory thumbnail cache byte cap** (`kMaxMemThumbBytes`, 32 MiB): the thumbnail LRU now bounds RAM by total bytes in addition to entry count, so a few unusually large thumbnails can't exhaust RAM; covered by new `thumbnail_manager_test.dart`
- **Network-error test coverage** (`camera_api_network_test.dart`): `CameraApi.listImages`/`deleteFile`/`deleteFiles` now tested against 404s, timeouts, connection failures, malformed records and corrupt FAT dates via an injectable `http.Client`
- **Localization tests** (`l10n_test.dart`): verify key parity across `en`/`ru`/`uk` ARB files, no orphan/empty translations, placeholder consistency, and that every supported locale resolves
- **Shared test helpers** (`test/helpers/test_helpers.dart`): `FakePathProvider` and `fixedResponseClient` extracted from duplicated mock-init code in the disk-cache and preview-screen tests

### Changed
- Replaced silently swallowed `catch (_) {}` blocks across services, screens and dialogs with logged handlers that capture the error and stack trace
- Extracted magic numbers into named constants: camera request/download/probe timeouts, mode-switch delay, disk/memory cache caps, thumbnail concurrency, batch-flush interval, QR success delay, preview load timeout, preview keep-neighbors and preview image size; removed duplicate constants and resolved the `_keepNeighbors` TODO
- Unified filename sanitisation into a single `sanitizeFilename` (`lib/services/filename_sanitizer.dart`), replacing the duplicate copies in `camera_api` and both file savers
- Extracted shared `_showSnack` / `_confirm` helpers in `HomeScreen` (removed duplicated SnackBar and confirmation-dialog code in download/delete handlers) and a shared `_itemDecoration` in `PhotoGrid`
- Stricter linting in `analysis_options.yaml`: `avoid_print` (as error), `use_build_context_synchronously`, `unawaited_futures`, `cancel_subscriptions`, `close_sinks`, `prefer_final_locals`, `directives_ordering`
- Fire-and-forget futures are now explicitly marked with `unawaited(...)`; imports sorted per `directives_ordering`
- Thumbnail fetch timeout now uses the shared `kCameraRequestTimeout` constant instead of an inline literal
- `CameraApi` accepts an optional injected `http.Client` (`CameraApi({client})`) for testability; production behaviour is unchanged
- Upgraded dependencies to their latest compatible versions (`media_scanner`, `shared_preferences`, `url_launcher` and transitive packages)
- Updated the Android toolchain to satisfy the refreshed AndroidX dependencies: `compileSdk`/`targetSdk` 35 → 36, Android Gradle Plugin 8.6.0 → 8.9.1, Gradle wrapper 8.7 → 8.11.1, NDK 26.1 → 28.2

### Fixed
- Preview screen download/delete icon tooltips now read "Download"/"Delete" instead of the all-caps action labels

## [1.2.0] - 2026-04-17

### Added
- **Test Suite**: 61 unit and widget tests covering caching, deletion, paging, QR decoding and connection history
- **Dependency Injection**: Photo preview screen accepts optional `CameraApi` and `http.Client` for testability

### Changed
- Disk cache LRU index writes are now debounced (fewer `SharedPreferences` writes while browsing)
- Hardened filename sanitization for downloaded photos (path traversal, NUL, control chars, Windows reserved names)
- Connection history saves are serialized to prevent race conditions under rapid writes

### Fixed
- Crash (`RangeError`) when deleting the last photo from the preview screen
- Race condition when the disk image cache was accessed before full initialization
- Release APK signing configuration

## [1.1.0] - 2026-04-06

### Added
- **Photo Preview**: Full-screen image viewer with swipe navigation and pinch-to-zoom
- **Preview Download/Delete**: Download or delete photos directly from preview screen (delete with confirmation)
- **Image Preloading**: Preload ±2 neighbor images for smooth swiping
- **Disk Image Cache**: Persistent LRU cache (150 images) for thumbnails and previews across sessions
- **Connection History**: Save and recall previously connected cameras
- **Auto-Connect**: Automatically connect to last used camera on startup
- **Saved Cameras List**: Quick reconnect from error screen without rescanning QR
- **Status Messages**: Detailed connection progress (checking camera, connecting WiFi, loading files...)
- **Version Info**: App version displayed in About dialog

### Changed
- Retry camera connection up to 3 times after WiFi switch (1s delay)
- WiFi connection from saved cameras happens directly without navigating to QR screen
- Loading screen shows context-aware messages instead of generic "Connecting..."

### Fixed
- Error screen content centered horizontally and vertically
- Saved cameras list no longer shifts left when empty

## [1.0.0] - 2026-03-15

### Initial Release
- Connect to Olympus cameras via WiFi (QR code scan or manual SSID/password)
- Browse photos in grid or list view
- Filter photos by date range
- Batch select, download, and delete files
- RAW/ORF file toggle
- Download progress dialog with per-file tracking
- Delete progress dialog with per-file tracking
- Progressive file list loading
- Thumbnail caching (in-memory)
- Android and Web support