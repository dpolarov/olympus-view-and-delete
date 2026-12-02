# Notification cancellation — scoped verification

This change connects the foreground notification action to the existing native cancelAll path, without changing transfer/storage algorithms, SDKs, permissions or app identity.

- CI: Android APK/AAB compilation and existing automated tests must pass.
- On the test tablet, start a large camera video plus one queued file, press Home, expand the notification and tap Cancel downloads.
- Confirm the active transfer stops, remaining queued jobs do not start, incomplete local file is cleaned up and completed files stay intact. The original camera files must not be deleted.
- Return to the app and confirm the queue is no longer active/recoverable. Start another download to confirm ordinary downloads still work.
- Check the localized action label. Record the foreground service demonstration only with the verified build.

The cancel receiver is not exported; the immutable explicit PendingIntent is scoped to a unique in-memory queue token. An obsolete notification cannot cancel a later queue. No independent hardware test has been performed yet.
