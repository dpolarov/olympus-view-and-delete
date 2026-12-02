package com.flynew.photomanager

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Handles only the explicit, immutable action on the current download notification. */
class DownloadCancelReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != ACTION_CANCEL) return
        val token = intent.data?.lastPathSegment ?: return
        BackgroundDownloadService.cancelAll(context, expectedToken = token)
    }

    companion object {
        const val ACTION_CANCEL = "com.flynew.photomanager.CANCEL_DOWNLOADS"
    }
}
