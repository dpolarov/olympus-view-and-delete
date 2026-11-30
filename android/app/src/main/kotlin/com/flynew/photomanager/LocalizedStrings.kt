package com.flynew.photomanager

import android.content.Context
import android.content.res.Configuration
import java.util.Locale

object LocalizedStrings {
    fun text(context: Context, id: Int, vararg arguments: Any): String {
        val language = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.app_locale", null)
        val configuration = Configuration(context.resources.configuration)
        if (language != null) configuration.setLocale(Locale.forLanguageTag(language))
        return context.createConfigurationContext(configuration).getString(id, *arguments)
    }
}
