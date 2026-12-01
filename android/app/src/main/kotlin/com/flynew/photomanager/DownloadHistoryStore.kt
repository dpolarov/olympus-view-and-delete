package com.flynew.photomanager

import android.content.Context

class DownloadHistoryStore(context: Context) {
    private val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun getKeys(): Set<String> = synchronized(lock) {
        prefs.getStringSet(KEY_DOWNLOADED, emptySet())?.toSet() ?: emptySet()
    }

    fun getCameraKeys(): Set<String> = synchronized(lock) {
        prefs.getStringSet("camera_downloaded_keys", emptySet())?.toSet() ?: emptySet()
    }

    fun mark(key: String, cameraIdentity: String? = null) {
        if (key.isBlank()) return
        synchronized(lock) {
            val updated = getKeys().toMutableSet()
            updated.add(key)
            // The background service marks a file immediately before it can
            // report completion. Use a synchronous commit so Flutter cannot
            // observe the completed worker before the final key is durable.
            val editor = prefs.edit().putStringSet(KEY_DOWNLOADED, updated)
            if (cameraIdentity != null) {
                val cameraKeys = getCameraKeys().toMutableSet()
                cameraKeys.add("$cameraIdentity|$key")
                editor.putStringSet("camera_downloaded_keys", cameraKeys)
            }
            check(editor.commit())
        }
    }

    companion object {
        private const val PREFS_NAME = "olympus_download_history"
        private const val KEY_DOWNLOADED = "downloaded_keys"
        private val lock = Any()
    }
}
