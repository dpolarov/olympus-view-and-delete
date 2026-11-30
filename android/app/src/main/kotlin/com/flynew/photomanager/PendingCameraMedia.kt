package com.flynew.photomanager

import android.content.ContentUris
import android.content.Context
import android.os.Build
import android.provider.MediaStore

/** Reconciles only unpublished files owned by this app after process death. */
object PendingCameraMedia {
    @Suppress("DEPRECATION")
    fun reconcile(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        // A normal query hides pending rows even with IS_PENDING in selection.
        val collection = MediaStore.setIncludePending(
            MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY))
        val selection = "${MediaStore.MediaColumns.IS_PENDING}=1 AND " +
            "${MediaStore.MediaColumns.OWNER_PACKAGE_NAME}=? AND " +
            "${MediaStore.MediaColumns.RELATIVE_PATH}=?"
        context.contentResolver.query(collection, arrayOf(MediaStore.MediaColumns._ID),
            selection, arrayOf(context.packageName, "DCIM/OlympusView/"), null)?.use { cursor ->
            while (cursor.moveToNext()) {
                context.contentResolver.delete(
                    ContentUris.withAppendedId(collection, cursor.getLong(0)), null, null)
            }
        }
    }
}
