package com.flynew.photomanager

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager
import java.security.MessageDigest

/** Identity comes from the network carrying camera traffic, never saved history or IP. */
data class CameraDownloadIdentity(val fingerprint: String, val network: Network) {
    companion object {
        private val confirmedNetworks = mutableMapOf<Network, String>()

        // Only called after Android satisfies wifi_iot's exact-SSID request and
        // binds the process to the returned Network. Never infer this from history.
        fun confirmConnected(context: Context, ssid: String): CameraDownloadIdentity {
            check(ssid.isNotBlank()) { "camera_identity_unavailable" }
            val manager = context.getSystemService(ConnectivityManager::class.java)
            val network = manager.boundNetworkForProcess ?: error("camera_identity_unavailable")
            check(manager.getNetworkCapabilities(network)
                ?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true)
            val fingerprint = fingerprint(ssid)
            synchronized(confirmedNetworks) { confirmedNetworks[network] = fingerprint }
            return CameraDownloadIdentity(fingerprint, network)
        }

        private fun fingerprint(value: String): String = MessageDigest.getInstance("SHA-256")
            .digest(value.toByteArray(Charsets.UTF_8)).joinToString("") { "%02x".format(it) }

        fun isCurrentSsid(context: Context, ssid: String): Boolean =
            ssid.isNotBlank() && runCatching { capture(context).fingerprint == fingerprint(ssid) }
                .getOrDefault(false)

        fun capture(context: Context): CameraDownloadIdentity {
            val manager = context.getSystemService(ConnectivityManager::class.java)
            val network = cameraNetwork(manager)
            val confirmed = synchronized(confirmedNetworks) { confirmedNetworks[network] }
            return CameraDownloadIdentity(confirmed ?: directFingerprint(context, manager, network), network)
        }

        // Read-only UI status. An unverified route must never authorize the queue.
        fun linkAvailable(context: Context, expected: String?): Boolean = try {
            if (expected != null) capture(context).fingerprint == expected
            else {
                cameraNetwork(context.getSystemService(ConnectivityManager::class.java))
                true
            }
        } catch (_: Exception) { false }

        private fun cameraNetwork(manager: ConnectivityManager): Network {
            val candidates = listOfNotNull(manager.boundNetworkForProcess) + manager.allNetworks.toList()
            val network = candidates.firstOrNull { candidate ->
                manager.getLinkProperties(candidate)?.routes?.any {
                    it.gateway?.hostAddress == "192.168.0.10"
                } == true
            }
                ?: error("camera_identity_unavailable")
            val capabilities = manager.getNetworkCapabilities(network)
                ?: error("camera_identity_unavailable")
            check(capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) {
                "camera_identity_unavailable"
            }
            return network
        }

        @Suppress("DEPRECATION")
        private fun directFingerprint(context: Context, manager: ConnectivityManager, network: Network): String {
            // getNetworkCapabilities always redacts SSID/BSSID. On Android 12+
            // getConnectionInfo returns the local-only link initiated by this app.
            val info = context.applicationContext
                .getSystemService(WifiManager::class.java).connectionInfo
            val ssid = info?.ssid?.trim('"').orEmpty()
            val bssid = info?.bssid.orEmpty()
            check(ssid.isNotBlank() && ssid != WifiManager.UNKNOWN_SSID &&
                bssid.isNotBlank() && bssid != "02:00:00:00:00:00") {
                "camera_identity_unavailable"
            }
            val ip = (0..3).joinToString(".") { ((info.ipAddress ushr (it * 8)) and 255).toString() }
            check(manager.getLinkProperties(network)?.linkAddresses?.any {
                it.address.hostAddress == ip
            } == true) { "camera_identity_unavailable" }
            return fingerprint(ssid)
        }
    }
}
