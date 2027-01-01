# Camera WiFi Manager — WiFi File Manager for Olympus & OM System Cameras

Demo mode works without a camera.

Formerly known as Olympus View. Existing package identity and download folder are unchanged.

> Manage, download, and delete photos on Olympus and OM System cameras over the camera's local WiFi network. Camera WiFi Manager is an unofficial cross-platform alternative to OI.Share for Android, Windows, macOS, and Web.

**Current source release:** v1.4.7+31 — January 1, 2027<br>
[Google Play](https://play.google.com/store/apps/details?id=com.flynew.photomanager)<br>
**Source:** https://github.com/dpolarov/olympus-view-and-delete  
**Latest release:** https://github.com/dpolarov/olympus-view-and-delete/releases/latest  
**Android APK:** https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Android.apk

You can try Demo mode without a camera.

Camera WiFi Manager is not affiliated with, endorsed by, or sponsored by OM Digital Solutions, Olympus Corporation, or OM System.

## Why Camera WiFi Manager instead of OI.Share?

OM Image Share also supports selecting multiple files and dates. Camera WiFi Manager focuses on direct camera file management:

- Delete files directly from a compatible camera over WiFi.
- Select and download groups of files by date.
- Keep Android downloads running in the background while the app is minimized or the screen is off.
- Remember successfully downloaded files with persistent green markers.
- Select all currently visible files carrying the downloaded marker, making it easy to remove already-copied photos from the camera in one batch.
- Choose whether the gallery shows **RAW only**, **JPG only**, or **RAW + JPG** when shooting paired files; camera video files remain visible in every still-photo filter mode.
- Run on Android, Windows, macOS, and in a browser.
- Inspect and build the source code yourself.

## Supported cameras

The project currently lists these WiFi-capable Olympus / OM System models:

- OM System OM-1
- OM System OM-1 Mark II
- OM System OM-5
- Olympus E-M1 Mark II
- Olympus E-M1 Mark III
- Olympus E-M5 Mark II
- Olympus E-M5 Mark III
- Olympus E-M10 Mark III
- Olympus E-M10 Mark IV
- Olympus TG-6
- Olympus TG-7
- Olympus E-PL10
- Olympus PEN E-P7

The implementation communicates with cameras using the Olympus OPC communication interface over local WiFi. Compatibility depends on the camera exposing the expected OPC endpoints and QR/connection format.

## Features

### QR-code connection

On Android, scan the QR code displayed by the camera. Camera WiFi Manager decodes Olympus/OM System OIS1 and OIS3 QR formats and extracts the camera WiFi connection information.

### Browse photos and videos

Load the camera's file list with previews and browse in grid or list form. The app traverses camera folders and supports date filtering. Large grid tiles prefer the camera's `get_screennail.cgi` JPEG preview (first frame for movies). The small thumbnail endpoint remains available as a fallback. Full-screen viewing prefers the camera's screennail preview and falls back to a 1920 px resize request. MOV, MP4, M4V, AVI, MTS and M2TS files remain visible independently of the RAW/JPG still-photo filter.

### Delete files from the camera

Long-press a file to enter selection mode, select one or more files, and delete them directly from the camera memory card over WiFi.

### Select by date

Select a file and use date-based selection to select files from the same date in one operation.

### RAW / JPG file-type filter

Choose **RAW only**, **JPG only**, or **RAW + JPG**. RAW includes ORF, DNG and generic RAW files; JPG includes JPG and JPEG. The selected mode is saved and restored the next time Camera WiFi Manager starts. Video files are not hidden by this still-photo filter.

### Download files

Download selected photos and videos with progress information. On Android, downloaded photos and videos are saved to user-accessible media storage. ORF, DNG and RAW files use the Android image MediaStore collection, while camera movies use `MediaStore.Video` with the appropriate video MIME type. Both are stored under `DCIM/OlympusView`.

### Background download on Android

Android transfers can continue while Camera WiFi Manager is minimized or the screen is off. System notifications report progress and completion. Download history is committed before the background worker finishes, and the app performs a final history refresh so the last successful file receives its persistent green marker too.

### Persistent downloaded markers and preview cache

Successfully transferred files receive a green downloaded marker that survives normal app restarts and updates. In selection mode, **Select downloaded** selects all currently visible green-marked files so they can be deleted from the camera after they have been safely copied. Gallery previews are cached persistently; v1.3.13 keeps up to 1000 entries, persists movie previews and their thumbnail fallback, and makes background/Wi-Fi transitions retry interrupted preview requests instead of leaving broken tiles.

### In-app GitHub update flow

The direct GitHub APK build can check for newer GitHub releases. Download progress, waiting-for-network state, retry/cancel controls, and an Install action remain visible in the app. Camera auto-connect is paused while an application update needs internet so camera WiFi cannot silently stall the APK download.

The Google Play flavor disables external APK self-install/update behavior.

## How to use

1. Enable WiFi on the Olympus / OM System camera.
2. Android: open Camera WiFi Manager and scan the QR code displayed by the camera.
3. Windows/macOS/Web: connect the computer to the camera's WiFi network and open Camera WiFi Manager.
4. Wait for the file list and previews to load.
5. Long-press a file to enter file-selection mode.
6. Use selection tools for date-based selection or downloaded-file selection.
7. Download selected files, or delete selected files from the camera.
8. Open the file-type filter and choose **RAW only**, **JPG only**, or **RAW + JPG**. Camera WiFi Manager remembers the choice for the next launch; video files remain visible.

## Downloads

### Android

Latest direct-install APK:

https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Android.apk

### Windows

Latest portable Windows x64 build:

https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Windows.zip

### macOS

Latest macOS arm64 build. Unzip and move Camera WiFi Manager to Applications; connect the
computer to the camera's WiFi network before opening it.

https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-macOS.zip

### Web

[Open the hosted Web app](https://dpolarov.github.io/olympus-view-and-delete/app/). A downloadable ZIP is also available for local hosting.

Latest Web build ZIP. Extract it, serve the directory over local HTTP (the ZIP includes a README), and connect the computer to the camera's WiFi network before using Camera WiFi Manager.

https://github.com/dpolarov/olympus-view-and-delete/releases/latest/download/OlympusView-Web.zip

## Important signing migration in v1.3.6

Releases through v1.3.5 used a temporary legacy Android debug signing certificate. v1.3.6 introduced the permanent production signing identity.

Android does not allow an APK signed by an unrelated certificate to replace an installed application with the same package name. Therefore, users with direct APK versions **v1.3.5 or older must uninstall Camera WiFi Manager and install v1.3.6 once**.

That uninstall clears Camera WiFi Manager's local settings and downloaded-marker history. It does **not** delete photos already saved on the phone and does not delete files on the camera.

After v1.3.6 has been installed, later direct APK releases use the same permanent production signing identity and can update normally.

## Technical details

### Application

- Flutter 3.47.5 / Dart 3.13
- Material 3 UI
- Android package: `com.flynew.photomanager`
- Android build stack: Gradle 9.3.1, AGP 9.1.1, Kotlin 2.4.20, Java/Kotlin 17, compileSdk 37, targetSdk 36.
- Android direct APK and Google Play flavors are built separately.

### Camera protocol

Camera WiFi Manager communicates directly with the camera over HTTP on the local camera WiFi network. Compatible cameras normally expose the interface at `192.168.0.10`.

Common OPC endpoints used by the project include:

- File list: `GET /get_imglist.cgi?DIR=/DCIM`
- Thumbnail / compact list preview: `GET /get_thumbnail.cgi?DIR=<path>`
- Preferred still-image grid preview: `GET /get_screennail.cgi?DIR=<path>`
- Preferred movie grid / full-screen preview: `GET /get_screennail.cgi?DIR=<path>`
- Full-screen fallback: `GET /get_resizeimg.cgi?DIR=<path>&size=1920`
- Delete: `GET /exec_erase.cgi?DIR=<path>`
- Download: `GET /<path>`
- Play mode: `GET /switch_cammode.cgi?mode=play`
- Camera info: `GET /get_caminfo.cgi`

### QR decoding

The app supports OIS1 and OIS3 camera QR formats. These contain encoded WiFi connection data and, on some cameras, Bluetooth information. Camera WiFi Manager decodes the values locally on the device.

## Privacy summary

Camera WiFi Manager has no user accounts, advertising, developer analytics backend, or developer-operated cloud photo storage. Camera photos and saved camera WiFi credentials are handled locally by the application. Starting with Android 1.4.1, QR recognition uses local ZXing without Google ML Kit. The full privacy policy retains the earlier versions' ML Kit disclosure.

Full privacy policy:

https://dpolarov.github.io/olympus-view-and-delete/privacy.md

## v1.4.7 highlights

- Camera WiFi Manager is now on Google Play. The website and README include a download link and QR code.

## v1.4.6 highlights

- Added offline Help and FAQ, camera connection guidance, and in-app privacy policy.

## v1.4.5 highlights

- Improved Demo Mode with swipeable previews, grid/list views and RAW/JPG/date filters.
- Fixed home status messages when switching languages.
- Added guidance and connection actions when no cameras are saved.

## v1.4.4 highlights

- Added Simplified Chinese (简体中文) interface and Android notification translations.
- Select Chinese in the language menu or follow the device language.

## v1.4.3 highlights

- Cancel the download queue directly from the Android notification.
- Includes the offline QR scanner and new app icon from previous releases.

## v1.4.2 highlights

- New Camera WiFi Manager icon for Android and the Web app.
- Includes all improvements from 1.4.1, including local ZXing QR recognition without ML Kit.

## v1.4.1 highlights

- Replaced Android QR scanning with local ZXing; removed Mobile Scanner and Google ML Kit, including its telemetry dependencies.
- QR scanning works without Internet access; saved camera connections, credentials and download history are preserved.
- Smaller Android APK and AAB; no external app telemetry was observed in the tested Play release sessions.

## v1.4.0 highlights

- Refreshed graphite interface, compact gallery controls and offline demo mode.
- One Android FIFO download queue for viewer and gallery, background progress, cancellation and completion notification; interrupted jobs can be resumed on the original camera.
- Encrypted saved camera credentials on Android, safer file deletion and validated downloads.
- Improved JPG/RAW/video previews, bounded fallback requests and persistent caching; same-camera reconnect retains gallery position and filters.
- Clearer connection and file-list errors, nine interface languages and a separate Play build without external updates.
- Known issue: reconnecting may occasionally require a second Retry.

## v1.3.14 highlights

- **New camera-shell interface:** graphite Material 3 surfaces replace purple/navy tones; coral marks primary actions and selection, sage marks completed downloads. More compact gallery toolbar with all actions accessible through its menu, updated photo grid and controls.
- **Sequential FIFO queue in the full-screen preview:** pressing Download on another photo or video adds it to the queue instead of interrupting an existing transfer.
- Swiping through files or leaving the preview screen no longer cancels queued downloads while Camera WiFi Manager remains running; repeated taps on an already queued file are deduplicated.
- **Overall queue progress** in the viewer and main gallery: completed / total files, files remaining, current filename, failures and a progress bar (calculated per completed file, not downloaded bytes).
- **Android notification sound** plays once after the preview download queue finishes, using the device's default tone and sound settings.
- A failed file does not stop later transfers and can be downloaded again; completed files receive updated green markers.
- The queue survives leaving the preview, **not a force-close of the application**. Existing Android background batch downloads are independent of this preview queue.
- Version: **1.3.14+23**. Users on v1.3.6 or newer can update normally once the signed GitHub release is published.

## v1.3.13 highlights

This is the first public release after **v1.3.11**. It includes the v1.3.12 development changes plus the final video fixes completed for v1.3.13.

- Camera **video files** (MOV, MP4, M4V, AVI, MTS and M2TS) remain visible independently of the RAW/JPG still-photo filter.
- Movie grid tiles use the camera's higher-quality **`get_screennail.cgi` first-frame JPEG** instead of stretching the small thumbnail whenever possible.
- Movie screennails and the low-resolution thumbnail fallback are **persistently cached**, so video previews are not downloaded again on every gallery visit.
- Gallery preview traffic pauses while the app is in the background and resumes only after the saved camera Wi-Fi and camera endpoint are available again; interrupted requests retry instead of becoming broken tiles.
- Successfully loaded previews are persisted before completion, and the persistent preview cache capacity is **1000 entries**.
- Android foreground and background movie downloads use **`MediaStore.Video` with correct MIME types**.
- Download history is committed before the Android background worker completes, followed by a final UI refresh, so successful videos — including the last file in a background batch — receive the persistent green downloaded marker.
- Build stack: **Flutter 3.47.5 / Dart 3.13, Gradle 9.3.1, AGP 9.1.1, Kotlin 2.4.20, Java/Kotlin 17, compileSdk 37, targetSdk 36**.
- Users on **v1.3.6 or newer** can update normally through the built-in updater.
- Version: **1.3.13+22**.

## v1.3.12 development snapshot

v1.3.12 was not published as a GitHub Release; its development changes are included in v1.3.13.

- Camera video files became visible independently of the RAW/JPG still-photo filter.
- Preview background/resume handling and retry behavior were hardened.
- Successfully loaded previews began being persisted before completion.
- The persistent preview cache was increased from 150 to 1000 entries.
- Flutter/Dart dependencies and the Android build stack were refreshed during development.

## v1.3.11 highlights

- Fixed **OM-1 gallery preview compatibility**: v1.3.10 requested resize size 480, but OM-1 advertises 1024, 1600, 1920 and 2048. Grid tiles now use the supported **1024 px resize preview** with the small thumbnail as fallback.
- The grid cache identity is now `grid1024`, preventing old 160×120 thumbnails and failed/obsolete 480-preview entries from being reused.
- Full-screen viewing now prefers **`get_screennail.cgi`** and falls back to **`get_resizeimg.cgi?size=1920`** when needed.
- The compact 72×72 list continues to use the small thumbnail endpoint to minimize Wi-Fi traffic.
- Users on **v1.3.6 or newer** can update normally through the built-in updater.
- Version: **1.3.11+20**.

## v1.3.10 highlights

- The **About** dialog now shows the actual recent release changes instead of an old generic feature list.
- The in-app changelog mentions the Android RAW/ORF/DNG download fix and the persistent **RAW only / JPG only / RAW + JPG** file-type filter, including restoration of the last selected mode.
- The in-app changelog is localized for English, Russian and Ukrainian and must stay synchronized with the repository and website changelogs for future releases.
- Large gallery tiles request a **480 px resized preview** first, with the small thumbnail kept as a fallback.
- A fresh `grid480` cache identity prevents older low-resolution cached thumbnails from being reused after the update.
- Gallery scaling uses high-quality filtering.
- Users on **v1.3.6 or newer** can update normally through the built-in updater.
- Version: **1.3.10+19**.

## v1.3.9 highlights

- Added a persistent three-state gallery filter: **RAW only**, **JPG only**, or **RAW + JPG**.
- RAW mode recognizes ORF, DNG and RAW files; JPG mode recognizes JPG and JPEG files.
- The selected file-type mode is restored automatically after restarting the app.
- Existing installations with no saved filter value start in **JPG only**, preserving the previous default behavior.
- Added regression tests for file-extension filtering and saved-filter restoration.
- Users on **v1.3.6 or newer** can update normally through the built-in updater.
- Version: **1.3.9+18**.

## v1.3.8 highlights

- Fixed Android downloads of Olympus **ORF** RAW files to `DCIM/OlympusView`.
- ORF, DNG and RAW files now use the Android image MediaStore collection, matching the JPEG save path and avoiding the `Primary directory DCIM not allowed` error.
- Foreground and background RAW downloads use the same corrected storage path.
- Successful RAW downloads receive the same persistent green downloaded marker as JPEG files.
- Users on **v1.3.6 or newer** can update normally through the built-in updater.
- Version: **1.3.8+17**.

## v1.3.7 highlights

- Thumbnail disk-cache lookup now completes before consuming a camera-network slot, preventing cache hits from starving real camera transfers.
- Full-screen preview cache stays bounded during rapid paging, even when swiping faster than neighbor preloading.
- Non-200 camera download responses are rejected instead of being saved as files.
- Failed, invalid, or truncated transfers are prevented from poisoning persistent thumbnail and preview caches.
- New on-device Android integration tests exercise a fake Olympus camera over real TCP sockets, filesystem cache persistence, failure paths, and thumbnail concurrency.
- Users on **v1.3.6 or newer** can update normally; users on **v1.3.5 or older** still need the one-time reinstall introduced in v1.3.6.
- Version: **1.3.7+16**.

Detailed changelog:

https://raw.githubusercontent.com/dpolarov/olympus-view-and-delete/master/CHANGELOG.md

## Source and feedback

Source repository and issue tracker:

https://github.com/dpolarov/olympus-view-and-delete

Human-readable project website:

https://dpolarov.github.io/olympus-view-and-delete/
