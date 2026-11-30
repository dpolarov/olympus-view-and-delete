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
        startForeground(PROGRESS_NOTIFICATION_ID, buildProgressNotification(0, total, "Starting download…"))
        Thread {
            val history = DownloadHistoryStore(this)
            while (true) {
                val item = synchronized(lock) {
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
                try {
                    check(!cancelActive)
                    downloadAndSave(item.getString("url"), filename, item.optLong("size", 0))
                    history.mark(key)
                    ok = true
                } catch (_: Exception) {
                    // Failure is recorded, and the next queued file still runs.
                } finally {
                    synchronized(lock) {
                        if (!ok) failed++
                        done++
                        keys.remove(key)
                        activeItem = null
                        cancelActive = false
                        persist(this)
                    }
                }
                updateProgress(done, total, filename)
            }
        }.start()
        return START_NOT_STICKY
    }

    private fun downloadAndSave(url: String, filename: String, expected: Long) {
        val connection = URL(url).openConnection() as HttpURLConnection
        synchronized(lock) {
            check(!cancelActive)
            activeConnection = connection
        }
        try {
            connection.connectTimeout = 15_000
            connection.readTimeout = 120_000
            connection.requestMethod = "GET"
            connection.setRequestProperty("User-Agent", "OI.Share v2")
            connection.setRequestProperty("Host", "192.168.0.10")
            connection.setRequestProperty("Connection", "Keep-Alive")
            connection.connect()

            if (connection.responseCode !in 200..299) {
                error("Camera returned HTTP ${connection.responseCode}")
            }

            connection.inputStream.buffered().use { input ->
                saveStream(filename, input, expected)
            }
        } finally {
            connection.disconnect()
            synchronized(lock) { activeConnection = null }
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
                check(count > 0 && (expected <= 0 || count == expected)) { "Incomplete download" }
                output.flush()
            } ?: error("MediaStore could not open destination")

            check(!cancelActive)
            values.clear()
            values.put(MediaStore.MediaColumns.IS_PENDING, 0)
            contentResolver.update(uri, values, null, null)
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

        val file = File(directory, filename)
        val temporary = File.createTempFile("camera-", ".part", directory)
        try {
        FileOutputStream(temporary).use { output ->
            val count = copyChecked(input, output)
                check(count > 0 && (expected <= 0 || count == expected)) { "Incomplete download" }
            output.flush()
        }
        check(!cancelActive)
        check(temporary.renameTo(file)) { "Unable to commit file" }
        } finally { temporary.delete() }
        MediaScannerConnection.scanFile(
            this,
            arrayOf(file.absolutePath),
            arrayOf(mimeTypeFor(filename)),
            null,
        )
    }

    private fun copyChecked(input: InputStream, output: java.io.OutputStream): Long {
        val buffer = ByteArray(64 * 1024)
        var count = 0L
        while (true) {
            check(!cancelActive) { "Cancelled" }
            val read = input.read(buffer)
            if (read < 0) break
            output.write(buffer, 0, read)
            count += read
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

    private fun buildProgressNotification(done: Int, total: Int, filename: String): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_PROGRESS)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        return builder
            .setSmallIcon(R.drawable.ic_download_notification)
            .setContentTitle("Camera WiFi Manager — downloading")
            .setContentText("$done / $total · $filename")
            .setOnlyAlertOnce(true)
            .setOngoing(true)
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
            "$success file(s) downloaded"
        } else {
            "$success downloaded, $failed failed"
        }

        val notification = builder
            .setSmallIcon(R.drawable.ic_download_notification)
            .setContentTitle("Camera WiFi Manager — download complete")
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
            "Camera downloads",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Progress while photos and videos are downloaded from the camera"
            setSound(null, null)
        }
        val complete = NotificationChannel(
            CHANNEL_COMPLETE,
            "Download completed",
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = "Alerts when camera downloads finish"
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

        private var activeItem: JSONObject? = null
        @Volatile private var cancelActive = false
        private var activeConnection: HttpURLConnection? = null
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
                val raw = context.getSharedPreferences("camera_download_queue", Context.MODE_PRIVATE)
                    .getString("items", "[]") ?: "[]"
                val items = JSONArray(raw)
                val completed = DownloadHistoryStore(context).getKeys()
                for (i in 0 until items.length()) {
                    val item = items.getJSONObject(i)
                    val key = item.getString("historyKey")
                    if (!completed.contains(key) && keys.add(key)) pending.addLast(item)
                }
                total = pending.size
                restored = true
            }
        }

        fun cancelAll(context: Context) {
            val connection = synchronized(lock) {
                pending.forEach { keys.remove(it.getString("historyKey")) }
                total -= pending.size
                pending.clear()
                cancelActive = activeItem != null
                persist(context)
                activeConnection
            }
            if (connection != null) Thread { connection.disconnect() }.start()
        }

        fun enqueue(context: Context, items: JSONArray, launch: () -> Unit) = synchronized(lock) {
            restore(context)
            val incoming = (0 until items.length()).map { items.getJSONObject(it) }
            if (!isRunning) {
                total = pending.size
                done = 0
                failed = 0
            }
            for (item in incoming) {
                if (keys.add(item.getString("historyKey"))) {
                    pending.addLast(item)
                    total++
                }
            }
            persist(context)
            if (!isRunning && pending.isNotEmpty()) {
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
                "failed" to failed, "filename" to activeFilename)
        }

        @Volatile
        var isRunning: Boolean = false
            private set
    }
}
