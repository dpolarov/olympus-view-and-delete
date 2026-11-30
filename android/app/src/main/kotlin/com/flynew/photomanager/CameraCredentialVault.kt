package com.flynew.photomanager

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Android-only AES-GCM vault. No plaintext fallback when Keystore fails. */
object CameraCredentialVault {
    private const val ALIAS = "camera_wifi_credentials_v1"

    private fun key(): SecretKey {
        val store = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (store.getKey(ALIAS, null) as? SecretKey)?.let { return it }
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").apply {
            init(KeyGenParameterSpec.Builder(ALIAS,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256).build())
        }.generateKey()
    }

    fun register(context: Context, engine: FlutterEngine) {
        val prefs = context.getSharedPreferences("camera_credential_vault", Context.MODE_PRIVATE)
        MethodChannel(engine.dartExecutor.binaryMessenger, "com.flynew.photomanager/credentials")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "read" -> {
                            val blob = prefs.getString("ciphertext", null)
                            if (blob == null) {
                                result.success(null)
                            } else {
                                val parts = blob.split(":")
                                val cipher = Cipher.getInstance("AES/GCM/NoPadding")
                                cipher.init(Cipher.DECRYPT_MODE, key(),
                                    GCMParameterSpec(128, Base64.decode(parts[0], Base64.NO_WRAP)))
                                val json = JSONArray(String(cipher.doFinal(
                                    Base64.decode(parts[1], Base64.NO_WRAP)), Charsets.UTF_8))
                                result.success((0 until json.length()).map { json.getString(it) })
                            }
                        }
                        "write" -> {
                            val entries = requireNotNull(call.argument<List<String>>("entries"))
                            val cipher = Cipher.getInstance("AES/GCM/NoPadding")
                            cipher.init(Cipher.ENCRYPT_MODE, key())
                            val encrypted = cipher.doFinal(JSONArray(entries).toString().toByteArray(Charsets.UTF_8))
                            val blob = Base64.encodeToString(cipher.iv, Base64.NO_WRAP) + ":" +
                                Base64.encodeToString(encrypted, Base64.NO_WRAP)
                            check(prefs.edit().putString("ciphertext", blob).commit())
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    result.error("credential_vault_error", "Secure camera storage unavailable", null)
                }
            }
    }
}
