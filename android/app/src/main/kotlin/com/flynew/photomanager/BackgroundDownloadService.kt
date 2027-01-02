package com.flynew.photomanager

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.IBinder
import android.provider.MediaStore
import org.json.JSONArray
import org.json.JSONObject
import java.util.ArrayDeque
import java.io.File
import java.io.FileOutputStream
import java.io.InputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL

class BackgroundDownloadService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (!isRunning) {
            stopSelf(startId)
            return START_NOT_STICKY
        }
        createNotificationChannels()
        startForeground(PROGRESS_NOTIFICATION_ID,
            buildProgressNotification(0, total, text(R.string.native_starting)))
        Thread {
            val history = DownloadHistoryStore(this)
            while (true) {
                val identity = try {
                    CameraDownloadIdentity.capture(this)
                } catch (_: Exception) {
                    null
                }
                val item = synchronized(lock) {
                    val next = pending.peekFirst()
                    if (next != null && (identity == null ||
                        next.optString("cameraIdentity") != identity.fingerprint)) {
                        queueError = "camera_mismatch"
                        activeFilename = null
                        stopForegroundCompat()
                        stopSelf(startId)
                        isRunning = false
                        return@Thread
                    }
                    pending.pollFirst()?.also {
                        activeItem = it
                        activeFilename = it.getString("filename")
                        persist(this)
                    }
                }
                if (item == null) {
                    synchronized(lock) {
                        if (pending.isEmpty()) {
                            stopForegroundCompat()
                            showCompletionNotification(done - failed, failed)
                            stopSelf(startId)
                            isRunning = false
                            activeFilename = null
                            return@Thread
                        }
                    }
                    continue
                }
                val filename = item.getString("filename")
                val key = item.getString("historyKey")
                updateProgress(done, total, filename)
                var ok = false
                var published = false
                var interrupted = false
                var sourceChanged = false
                try {
                    check(!cancelActive)
                    downloadAndSave(item, requireNotNull(identity))
                    published = true
                    history.mark(key, "${item.getString("cameraIdentity")}|${item.optString("requestId")}")
                    ok = true
                } catch (error: Exception) {
                    // Retry only transport failures or loss of the confirmed link.
                    // HTTP camera errors and local storage errors remain failures.
                    val current = try {
                        CameraDownloadIdentity.capture(this)
                    } catch (_: Exception) { null }
                    sourceChanged = error is SourceChanged
                    interrupted = !published && (sourceChanged || error is CameraTransferInterrupted ||
                        current == null || current != identity)
                } finally {
                    synchronized(lock) {
                        activeConnection = null
                        activeInput = null
                        if (interrupted && !cancelActive) {
                            // Persist the original request ID and dedup key, at the
                            // front of the queue, before reporting it recoverable.
                            if (item.has("dateRaw")) item.put("recheck", true)
                            pending.addFirst(item)
                            activeItem = null
                            activeFilename = null
                            queueError = if (sourceChanged) "camera_mismatch" else "network_interrupted"
                            persist(this)
                            stopForegroundCompat()
                            stopSelf(startId)
                            isRunning = false
                        } else {
                            partial(this, item)?.delete()
                            activeBytes = 0
                            if (ok) historyRevision++
                            if (!ok) failed++
                            done++
                            if (pending.none { it.getString("historyKey") == key }) keys.remove(key)
                            activeItem = null
                            cancelActive = false
                            persist(this)
                            interrupted = false
                        }
                    }
                }
                if (interrupted) return@Thread
                updateProgress(done, total, filename)
            }
        }.start()
        return START_NOT_STICKY
    }

    private class CameraTransferInterrupted(cause: Throwable? = null) : IOException(cause)

    private class SourceChanged : IOException()

    private fun open(identity: CameraDownloadIdentity, url: String): HttpURLConnection {
        val camera = URL(url)
        require(camera.protocol == "http" && camera.host == "192.168.0.10")
        val connection = identity.network.openConnection(camera) as HttpURLConnection
        synchronized(lock) {
            check(!cancelActive)
            activeConnection = connection
        }
        connection.instanceFollowRedirects = false
        connection.useCaches = false
        connection.connectTimeout = 15_000
        connection.readTimeout = 120_000
        connection.setRequestProperty("User-Agent", "OI.Share v2")
        connection.setRequestProperty("Accept-Encoding", "identity")
        return connection
    }

    private fun verifySource(item: JSONObject, identity: CameraDownloadIdentity, resumed: Boolean) {
        val slot = item.optInt("slot")
        if (slot != 0) {
            val probe = open(identity, "http://192.168.0.10/get_playtargetslot.cgi")
            try {
                if (probe.responseCode != 200) throw SourceChanged()
                val xml = probe.inputStream.bufferedReader().use { it.readText() }
                val match = Regex("<(?:playtargetslot|targetslot|slot)>\\s*([12])\\s*</(?:playtargetslot|targetslot|slot)>",
                    RegexOption.IGNORE_CASE)
                if (match.find(xml)?.groupValues?.get(1)?.toInt() != slot) throw SourceChanged()
            } finally {
                probe.disconnect()
            }
        }
        if (!resumed) return
        val path = URL(item.getString("url")).path
        val dir = path.substringBeforeLast('/')
        val listing = open(identity, "http://192.168.0.10/get_imglist.cgi?DIR=$dir")
        try {
            if (listing.responseCode != 200) throw SourceChanged()
            val found = listing.inputStream.bufferedReader().useLines { rows ->
                rows.any { row ->
                    CameraRange.matches(row, path, item.getLong("size"),
                        item.getInt("dateRaw"), item.getInt("timeRaw"))
                }
            }
            if (!found) throw SourceChanged()
        } finally {
            listing.disconnect()
        }
    }

    private fun downloadAndSave(item: JSONObject, identity: CameraDownloadIdentity) {
        val filename = item.getString("filename")
        val expected = item.optLong("size")
        val part = partial(this, item)
        val stage = part != null && isGalleryVideo(filename) && expected >= 16L * 1024 * 1024 &&
            item.has("dateRaw") && item.has("timeRaw") &&
            (part.exists() || cacheDir.usableSpace / 2 > expected)
        val file = if (stage) part else null
        val from = file?.length() ?: 0L
        activeBytes = from
        try {
            verifySource(item, identity, from > 0 || item.optBoolean("recheck"))
        } catch (e: SourceChanged) {
            throw e
        } catch (e: IOException) {
            throw CameraTransferInterrupted(e)
        }
        if (file != null && from == expected) {
            file.inputStream().buffered().use { saveStream(filename, it, expected) }
            return
        }
        val connection = try {
            open(identity, item.getString("url"))
        } catch (e: IOException) {
            throw CameraTransferInterrupted(e)
        }
        try {
            if (from in 1L until expected) connection.setRequestProperty("Range", "bytes=$from-")
            val status = try {
                connection.responseCode
            } catch (e: IOException) {
                throw CameraTransferInterrupted(e)
            }
            if (from > 0) rangeStatus = "HTTP $status"
            val offset = CameraRange.offset(status, connection.getHeaderField("Content-Range"),
                connection.contentLengthLong, from, expected)
            activeBytes = offset
            val stream = try {
                connection.inputStream.buffered()
            } catch (e: IOException) {
                throw CameraTransferInterrupted(e)
            }
            stream.use { input ->
                synchronized(lock) { activeInput = input }
                if (file == null) {
                    saveStream(filename, input, expected)
                    return
                }
                FileOutputStream(file, offset > 0).use { output ->
                    copyChecked(input, output, offset, expected)
                }
                if (file.length() != expected) throw CameraTransferInterrupted()
            }
            requireNotNull(file).inputStream().buffered().use { saveStream(filename, it, expected) }
        } finally {
            connection.disconnect()
            synchronized(lock) { activeConnection = null; activeInput = null }
        }
    }

    private fun saveStream(filename: String, input: InputStream, expected: Long) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            saveWithMediaStore(filename, input, expected)
        } else {
            saveLegacy(filename, input, expected)
        }
    }

    private fun saveWithMediaStore(filename: String, input: InputStream, expected: Long) {
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, filename)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeTypeFor(filename))
            put(
                MediaStore.MediaColumns.RELATIVE_PATH,
                "${Environment.DIRECTORY_DCIM}/OlympusView",
            )
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val collection = when {
            isGalleryImage(filename) ->
                MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            isGalleryVideo(filename) ->
                MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            else -> MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        }
        val uri = contentResolver.insert(collection, values)
            ?: error("MediaStore could not create destination")

        try {
            contentResolver.openOutputStream(uri, "w")?.use { output ->
                val count = copyChecked(input, output)
                if (count == 0L || (expected > 0 && count != expected)) throw CameraTransferInterrupted()
                output.flush()
            } ?: error("MediaStore could not open destination")

            synchronized(lock) {
                check(!cancelActive)
                values.clear()
                values.put(MediaStore.MediaColumns.IS_PENDING, 0)
                check(contentResolver.update(uri, values, null, null) == 1)
            }
        } catch (error: Exception) {
            contentResolver.delete(uri, null, null)
            throw error
        }
    }

    @Suppress("DEPRECATION")
    private fun saveLegacy(filename: String, input: InputStream, expected: Long) {
        if (
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            checkSelfPermission(Manifest.permission.WRITE_EXTERNAL_STORAGE) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            error("Storage permission is required")
        }

        val directory = File(
            Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DCIM),
            "OlympusView",
        )
        if (!directory.exists() && !directory.mkdirs()) {
            error("Could not create ${directory.absolutePath}")
        }

        // Never replace an earlier real photo with a same-named camera file.
        val file = File(directory, "${java.util.UUID.randomUUID()}-$filename")
        val temporary = File.createTempFile("camera-", ".part", directory)
        try {
        FileOutputStream(temporary).use { output ->
            val count = copyChecked(input, output)
                if (count == 0L || (expected > 0 && count != expected)) throw CameraTransferInterrupted()
            output.flush()
        }
        synchronized(lock) {
            check(!cancelActive)
            check(temporary.renameTo(file)) { "Unable to commit file" }
        }
        } finally { temporary.delete() }
        MediaScannerConnection.scanFile(
            this,
            arrayOf(file.absolutePath),
            arrayOf(mimeTypeFor(filename)),
            null,
        )
    }

    private fun copyChecked(input: InputStream, output: java.io.OutputStream,
        start: Long = 0, expected: Long = 0): Long {
        val buffer = ByteArray(64 * 1024)
        var count = 0L
        while (true) {
            check(!cancelActive) { "Cancelled" }
            val read = try {
                input.read(buffer)
            } catch (error: IOException) {
                throw CameraTransferInterrupted(error)
            }
            if (read < 0) break
            if (expected > 0) check(start + count + read <= expected)
            output.write(buffer, 0, read)
            count += read
            if (expected > 0) activeBytes = start + count
        }
        check(!cancelActive) { "Cancelled" }
        return count
    }

    private fun updateProgress(done: Int, total: Int, filename: String) {
        val manager = getSystemService(NotificationManager::class.java)
        manager.notify(
            PROGRESS_NOTIFICATION_ID,
            buildProgressNotification(done, total, filename),
        )
    }

    private fun cancelNotificationIntent(): PendingIntent {
        // Unique identity per queue prevents an old notification cancelling a new queue.
        val intent = Intent(this, DownloadCancelReceiver::class.java)
            .setAction(DownloadCancelReceiver.ACTION_CANCEL)
            .setData(Uri.parse("cwm-download://cancel/$queueToken"))
        return PendingIntent.getBroadcast(this, 0, intent, PendingIntent.FLAG_IMMUTABLE)
    }

    private fun buildProgressNotification(done: Int, total: Int, filename: String): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_PROGRESS)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        return builder
            .setSmallIcon(R.drawable.ic_download_notification)
            .setContentTitle(text(R.string.native_downloading_title))
            .setContentText("$done / $total · $filename")
            .setOnlyAlertOnce(true)
            .setOngoing(true)
            .addAction(
                Notification.Action.Builder(
                    null,
                    text(R.string.native_cancel_downloads),
                    cancelNotificationIntent(),
                ).build(),
            )
            .setProgress(total, done.coerceAtMost(total), false)
            .build()
    }

    private fun showCompletionNotification(success: Int, failed: Int) {
        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = launchIntent?.let {
            PendingIntent.getActivity(
                this,
                0,
                it,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_COMPLETE)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        val text = if (failed == 0) {
            text(R.string.native_files_downloaded, success.toString())
        } else {
            text(R.string.native_download_failures, success.toString(), failed.toString())
        }

        val notification = builder
            .setSmallIcon(R.drawable.ic_download_notification)
            .setContentTitle(text(R.string.native_complete_title))
            .setContentText(text)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()

        getSystemService(NotificationManager::class.java)
            .notify(COMPLETE_NOTIFICATION_ID, notification)
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java)
        val progress = NotificationChannel(
            CHANNEL_PROGRESS,
            text(R.string.native_progress_channel),
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = text(R.string.native_progress_description)
            setSound(null, null)
        }
        val complete = NotificationChannel(
            CHANNEL_COMPLETE,
            text(R.string.native_complete_channel),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = text(R.string.native_complete_description)
            enableVibration(true)
        }
        manager.createNotificationChannel(progress)
        manager.createNotificationChannel(complete)
    }

    private fun stopForegroundCompat() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
    }

    private fun text(id: Int, vararg arguments: Any): String {
        return LocalizedStrings.text(this, id, *arguments)
    }

    private fun isGalleryImage(filename: String): Boolean =
        when (filename.substringAfterLast('.', "").lowercase()) {
            "jpg", "jpeg", "png", "gif", "webp", "heic", "heif", "orf", "dng", "raw" -> true
            else -> false
        }

    private fun isGalleryVideo(filename: String): Boolean =
        when (filename.substringAfterLast('.', "").lowercase()) {
            "mov", "mp4", "m4v", "avi", "mts", "m2ts" -> true
            else -> false
        }

    private fun mimeTypeFor(filename: String): String =
        when (filename.substringAfterLast('.', "").lowercase()) {
            "jpg", "jpeg" -> "image/jpeg"
            "png" -> "image/png"
            "gif" -> "image/gif"
            "webp" -> "image/webp"
            "heic", "heif" -> "image/heic"
            "orf" -> "image/x-olympus-orf"
            "dng" -> "image/x-adobe-dng"
            "raw" -> "image/x-raw"
            "mov" -> "video/quicktime"
            "mp4", "m4v" -> "video/mp4"
            "avi" -> "video/x-msvideo"
            "mts", "m2ts" -> "video/mp2t"
            else -> "application/octet-stream"
        }

    companion object {

        private const val CHANNEL_PROGRESS = "olympus_camera_downloads"
        private const val CHANNEL_COMPLETE = "olympus_camera_download_complete"
        private const val PROGRESS_NOTIFICATION_ID = 3101
        private const val COMPLETE_NOTIFICATION_ID = 3102

        private val lock = Any()
        private val pending = ArrayDeque<JSONObject>()
        private val keys = mutableSetOf<String>()
        @Volatile private var total = 0
        @Volatile private var done = 0
        @Volatile private var failed = 0
        @Volatile private var activeFilename: String? = null

        @Volatile private var activeBytes = 0L
        @Volatile private var rangeStatus = "—"

        private fun partial(context: Context, item: JSONObject): File? {
            val id = item.optString("requestId")
            if (!id.matches(Regex("[0-9a-f-]{36}"))) return null
            return File(context.cacheDir, "camera-$id.part")
        }

        private var activeItem: JSONObject? = null
        @Volatile private var cancelActive = false
        @Volatile private var queueToken = ""
        private var activeConnection: HttpURLConnection? = null
        private var activeInput: InputStream? = null
        private var queueError: String? = null
        private var historyRevision = 0L
        private var restored = false

        private fun persist(context: Context) {
            val items = JSONArray()
            if (!cancelActive) activeItem?.let { items.put(it) }
            pending.forEach { items.put(it) }
            check(context.getSharedPreferences("camera_download_queue", Context.MODE_PRIVATE)
                .edit().putString("items", items.toString()).commit())
        }

        fun restore(context: Context) = synchronized(lock) {
            if (!restored) {
                PendingCameraMedia.reconcile(context)
                val raw = context.getSharedPreferences("camera_download_queue", Context.MODE_PRIVATE)
                    .getString("items", "[]") ?: "[]"
                val items = JSONArray(raw)
                val completed = DownloadHistoryStore(context).getCameraKeys()
                for (i in 0 until items.length()) {
                    val item = items.getJSONObject(i)
                    val key = item.getString("historyKey")
                    val cameraKey = "${item.optString("cameraIdentity")}|${item.optString("requestId")}|$key"
                    if (!completed.contains(cameraKey) && keys.add(key)) {
                        if (item.has("dateRaw")) item.put("recheck", true)
                        pending.addLast(item)
                    } else {
                        partial(context, item)?.delete()
                    }
                }
                total = pending.size
                restored = true
            }
        }

        fun cancelAll(context: Context, expectedToken: String? = null) {
            val resources = synchronized(lock) {
                if (expectedToken != null &&
                    (!isRunning || queueToken != expectedToken)) return
                pending.forEach {
                    keys.remove(it.getString("historyKey"))
                    partial(context, it)?.delete()
                }
                total -= pending.size
                pending.clear()
                activeBytes = 0
                cancelActive = activeItem != null
                activeItem?.let { keys.remove(it.getString("historyKey")) }
                queueError = null
                persist(context)
                Pair(activeConnection, activeInput)
            }
            Thread {
                try { resources.second?.close() } catch (_: Exception) { }
                resources.first?.disconnect()
            }.start()
        }

        fun enqueue(context: Context, items: JSONArray, identity: CameraDownloadIdentity,
            launch: () -> Unit) = synchronized(lock) {
            restore(context)
            val incoming = (0 until items.length()).map { items.getJSONObject(it) }
            check(incoming.all {
                !it.has("expectedNetwork") || it.optString("expectedNetwork") == identity.fingerprint
            }) { "camera_mismatch" }
            check(pending.all { it.optString("cameraIdentity") == identity.fingerprint } &&
                (activeItem == null || cancelActive ||
                    activeItem?.optString("cameraIdentity") == identity.fingerprint)) {
                "camera_mismatch"
            }
            queueError = null
            if (!isRunning) {
                total = pending.size
                done = 0
                failed = 0
            }
            for (item in incoming) {
                item.put("cameraIdentity", identity.fingerprint)
                if (keys.add(item.getString("historyKey"))) {
                    item.put("requestId", java.util.UUID.randomUUID().toString())
                    pending.addLast(item)
                    total++
                }
            }
            persist(context)
            if (!isRunning && pending.isNotEmpty()) {
                queueToken = java.util.UUID.randomUUID().toString()
                isRunning = true
                try {
                    launch()
                } catch (error: Exception) {
                    isRunning = false
                    throw error
                }
            }
        }

        fun status(): Map<String, Any?> = synchronized(lock) {
            mapOf("running" to isRunning, "recoverable" to (!isRunning && pending.isNotEmpty()), "total" to total, "done" to done,
                "failed" to failed, "filename" to activeFilename, "error" to queueError,
                "bytes" to activeBytes, "range" to rangeStatus,
                "size" to (activeItem ?: pending.peekFirst())?.optLong("size"),
                "slot" to (activeItem ?: pending.peekFirst())?.optInt("slot"),
                "historyRevision" to historyRevision)
        }

        @Volatile
        var isRunning: Boolean = false
            private set
    }
}
