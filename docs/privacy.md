# Camera WiFi Manager Privacy Policy

> Effective date for version 1.4.1 and later: December 2, 2026. Camera WiFi Manager is an unofficial camera utility. It has no user accounts, advertising, developer-operated analytics backend, or developer-operated cloud photo storage. Camera photos and camera WiFi credentials are handled locally on the user's device. Starting with Android 1.4.1, QR recognition uses local ZXing and no ML Kit or third-party analytics SDK. Earlier releases used ML Kit as described below. The project website and hosted Web app use third-party web analytics as described in the website section below; this analytics is not included in the Android or Windows applications.

The application was previously named Olympus View. The Android package identity is unchanged. Demo gallery actions are simulated in memory and do not transfer or delete real files.

## Developer and scope

This policy applies to the Camera WiFi Manager application published by the `dpolarov` project maintainer.

Camera WiFi Manager is not affiliated with or endorsed by OM Digital Solutions, Olympus, or OM System.

Project repository: https://github.com/dpolarov/olympus-view-and-delete

## Camera connection and nearby WiFi

Camera WiFi Manager connects directly to a compatible camera over the camera's local WiFi network.

On modern Android versions the app requests Nearby devices / Nearby WiFi access for this purpose. On Android 12L and older, Android requires location permission for the WiFi APIs used by the app.

Camera WiFi Manager does not use nearby WiFi information to derive, store, or transmit the user's physical location.

For a saved compatible camera, tapping its entry or retrying can use Bluetooth Low Energy to wake it before WiFi import. On Android 12 and newer this uses Nearby devices permissions for Bluetooth scanning and connection. Earlier Android versions use location permission for scanning. The app scans only during the connection attempt, uses the saved Bluetooth name and QR passcode locally to authenticate with the camera, and does not derive location from scan results. Wake diagnostics contain stage names and outcomes, without Bluetooth addresses, names, passcodes or raw packets.

## Camera and QR scanning

Camera permission is used only to scan a camera QR code containing connection information. QR image input and recognized barcode contents are processed on the device and are not sent by Camera WiFi Manager to the developer.

Starting with Android 1.4.1 (build 25), the QR scanner uses ZXing locally. It does not save camera frames or send QR images or decoded content to an external recognition or analytics service. The Android Play build does not include third-party analytics SDKs.

**Historical disclosure for Android versions through 1.4.0:** QR recognition was provided through Google ML Kit via the Mobile Scanner library. According to Google's ML Kit documentation, image recognition processing happens on-device and the image and recognition output are not sent to Google. ML Kit may send Google technical data such as device and application information, per-installation identifiers, performance metrics, API configuration, feature events, and error codes for diagnostics and usage analytics. Google states that this data is encrypted in transit and is not transferred by ML Kit to third parties.

## Saved camera credentials

If the user saves or reconnects to a camera, Camera WiFi Manager can store the camera SSID, WiFi password, security type, optional Bluetooth metadata, camera name, and last connection time in the app's local storage.

This information is used only to reconnect to the camera and is not sent to the Camera WiFi Manager developer. On Android, saved credentials are encrypted using Android Keystore-backed storage. Android application backup is disabled.

Saved camera entries can be removed from the connection screen. Uninstalling the application removes its app-local data.

## Photos and files

Photos, thumbnails, previews, and file metadata are transferred directly between the camera and the user's device over the camera's local network.

Camera WiFi Manager does not upload them to a developer-operated server or cloud service. Downloaded files are saved to user-accessible device storage. Temporary previews and thumbnails may be cached locally to improve performance.

## Network communication

Compatible cameras expose a local HTTP interface, normally at `192.168.0.10`.

The Android app permits cleartext HTTP only for that local camera address; unrelated network traffic is not granted a general cleartext exception. Local requests include file paths and commands for the user's camera. No developer server receives the camera files or connection credentials.

The Google Play flavor does not perform the GitHub update check. The direct-download GitHub flavor may contact GitHub to check and download application updates. External project links open in the user's browser when selected; the separate website policy below applies there.

## Advertising and accounts

Camera WiFi Manager contains no advertising SDK and does not require or provide a user account.

## Project website, Web analytics, and feedback form

The project website at `dpolarov.github.io/olympus-view-and-delete` and its hosted Web app use Cloudflare Web Analytics for aggregate traffic and page-performance measurement. According to Cloudflare's Web Analytics documentation, this service does not collect or use visitors' personal data and does not track individual end users across Cloudflare customers' Internet properties. The Cloudflare analytics beacon is part of the website deployment only and is not included in the Android or Windows applications.

The project website currently also contains Google Analytics for website traffic measurement. Google Analytics is limited to the website and is not included in the Android or Windows applications.

If a visitor voluntarily submits the website feedback form, the supplied name, email address, and message are transmitted to Formspree so that the maintainer can receive and respond to the message.

The website feedback form is not embedded in the Android app and is not required to use Camera WiFi Manager.

## Retention and deletion

App-local camera history and caches remain on the device until the user removes them, clears application data, or uninstalls the application.

Camera WiFi Manager does not maintain a server-side account database. Downloaded photos and videos in shared device storage can be managed separately using the device's file or gallery tools.

To request deletion of information previously sent through the project website feedback form, use the feedback form and identify the request as a privacy/deletion request.

## Children

Camera WiFi Manager is a general-purpose camera utility and is not specifically directed to children.

## Changes to this policy

This policy may be updated when application functionality, third-party SDK behavior, or legal requirements change. The effective date at the top indicates the current version.

## Contact

Privacy questions and deletion requests can be sent using the project feedback form:

https://dpolarov.github.io/olympus-view-and-delete/#feedback-en

The source code and issue tracker are available at:

https://github.com/dpolarov/olympus-view-and-delete
