# Google Play listing draft (not yet published)

Proposed category: Photography. Free, no ads or subscriptions. Contact address requires owner confirmation.

## English (default)

Title: Camera WiFi Manager

Formerly Olympus View.

Short description:
Browse, download and delete photos from compatible cameras over local Wi-Fi.

Full description:
Manage files directly on compatible Olympus and OM System cameras using local Wi-Fi. Connect using a supported camera QR code or connection details, browse thumbnails, select photos by date and transfer selected files to your Android device.

- Browse and preview camera photos.
- Download individual files or groups of files, including supported RAW files and videos.
- Delete selected camera files after confirmation.
- Filter photos by date and file type.
- Track previously downloaded files.
- Continue supported background transfers with a visible Android notification.

A compatible camera and local Wi-Fi connection are required for camera operations. OM System OM-1 passed the current physical core-transfer checks. Other listed compatible cameras, including Olympus TG-6, have not been retested for this release; compatibility may vary. No account is required.

This is an independent, unofficial app. It is not affiliated with or endorsed by Olympus, OM System or OM Digital Solutions.

Privacy policy: https://dpolarov.github.io/olympus-view-and-delete/privacy.html

## Reviewer instructions (draft)
No account is required. Select Try demo mode on the disconnected screen to explore a simulated gallery, selection, preview, download and deletion without camera hardware. No real files are transferred or deleted in demo mode. For real operations, on a compatible camera, enable smartphone Wi-Fi and display its connection QR code. On Android, open the app, scan the QR code, grant the relevant camera and nearby Wi-Fi permissions, connect and browse the gallery. Select a disposable test photo and download it. For background transfer, choose the background download option and observe the Android notification while the app is minimized. Deletion is irreversible: use only a disposable test file. Provide a real device demonstration video; do not claim these operations work without a camera.

## Closed testing
The owner's personal account was created after November 13, 2023. Recruit at least 12 continuously opted-in testers for 14 days; aim for 15–20 to allow for dropouts. Collect real feedback, including physical camera testing separately from demo testing.

## Before submission
- Confirm developer contact email and countries; review trademark usage. Prepare EN, RU, UK, DE, FR, PL, CS, SK and JA listings.
- Prepare actual current-build screenshots, 512x512 icon, 1024x500 feature graphic and foreground-service video.
- Review merged manifest and dependencies for Data Safety and permission declarations.
- Verify cancellation, error handling and storage on a physical Android device.
- Verify installation and upgrades using Play-delivered APKs.

## Internal testing release notes (en-US)

- Refreshed graphite interface, compact gallery controls and offline demo mode.
- One Android FIFO download queue for viewer and gallery, background progress, cancellation and completion notification; interrupted jobs can be resumed on the original camera.
- Encrypted saved camera credentials on Android, safer file deletion and validated downloads.
- Improved JPG/RAW/video previews, bounded fallback requests and persistent caching; same-camera reconnect retains gallery position and filters.
- Clearer connection and file-list errors, nine interface languages and a separate Play build without external updates.
- Known issue: reconnecting may occasionally require a second Retry.
