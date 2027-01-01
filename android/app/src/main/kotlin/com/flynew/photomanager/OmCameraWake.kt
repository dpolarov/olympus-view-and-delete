package com.flynew.photomanager

import android.annotation.SuppressLint
import android.bluetooth.*
import android.bluetooth.le.*
import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelUuid
import com.flynew.photomanager.OmBleProtocol.Action
import com.flynew.photomanager.OmBleProtocol.Exchange
import com.flynew.photomanager.OmBleProtocol.Request
import java.util.UUID

/** A single foreground attempt. All transitions, including cancellation, run on the main looper. */
@SuppressLint("MissingPermission")
@Suppress("DEPRECATION")
internal class OmCameraWake(
    private val context: Context,
    private val name: String,
    private val secret: ByteArray,
    private val progress: (String) -> Unit,
    private val complete: (String) -> Unit
) {
    private val handler = Handler(Looper.getMainLooper())
    private var done = false
    private var listener: ScanCallback? = null
    private var scanner: BluetoothLeScanner? = null
    private var link: BluetoothGatt? = null
    private var target: BluetoothDevice? = null
    private var action = Action.UNSUPPORTED
    private var connected = false
    private var exchange: Exchange? = null
    private val channels = listOf(OmBleProtocol.COMMAND, OmBleProtocol.RESPONSE, OmBleProtocol.EVENT)
    private var subscription = 0
    private var writing: UUID? = null
    private val expiry = Runnable { finish("timeout") }
    private var settling = false

    fun start() = guarded {
        if (name.isBlank() || secret.size !in 1..12) return@guarded finish("profile")
        handler.postDelayed(expiry, 90000)
        scan(false)
    }

    fun cancel() = finish("cancelled")

    private fun guarded(block: () -> Unit) {
        if (done) return
        try {
            block()
        } catch (_: SecurityException) {
            finish("permission")
        } catch (_: Exception) {
            finish("protocol")
        }
    }

    private val stageExpiry = Runnable { finish("timeout") }

    private fun stage(label: String, millis: Long = 10000) {
        handler.removeCallbacks(stageExpiry)
        handler.postDelayed(stageExpiry, millis)
        progress(label)
    }

    private fun stopScan() {
        val old = listener
        listener = null
        if (old != null) runCatching { scanner?.stopScan(old) }
        scanner = null
    }

    private fun closeLink() {
        val old = link
        link = null
        connected = false
        runCatching { old?.disconnect() }
        runCatching { old?.close() }
    }

    private fun finish(result: String) {
        if (done) return
        done = true
        handler.removeCallbacksAndMessages(null)
        stopScan()
        closeLink()
        exchange?.clear()
        secret.fill(0)
        complete(result)
    }

    private fun scan(rescan: Boolean) {
        val adapter = context.getSystemService(BluetoothManager::class.java)?.adapter
        val radio = adapter?.takeIf { it.isEnabled }?.bluetoothLeScanner ?: return finish("off")
        stage(if (rescan) "rescan" else "scan", if (rescan) 18000 else 8000)
        scanner = radio
        val callback = object : ScanCallback() {
            override fun onScanFailed(errorCode: Int) {
                handler.post { if (listener === this) finish("scanFailed") }
            }
            override fun onScanResult(callbackType: Int, result: ScanResult) {
                handler.post { guarded { if (listener === this) candidate(result, rescan) } }
            }
        }
        listener = callback
        val filter = ScanFilter.Builder().setServiceUuid(ParcelUuid(OmBleProtocol.SERVICE)).build()
        val settings = ScanSettings.Builder().setScanMode(ScanSettings.SCAN_MODE_LOW_LATENCY).build()
        radio.startScan(listOf(filter), settings, callback)
    }

    private fun candidate(result: ScanResult, rescan: Boolean) {
        val record = result.scanRecord ?: return
        if (record.deviceName != name || (rescan && result.device != target)) return
        val flags = listOf(0x04d0, 0x09f1).map {
            OmBleProtocol.flags(it, record.getManufacturerSpecificData(it))
        }.firstOrNull { it >= 0 } ?: return
        val next = OmBleProtocol.action(flags)
        if (rescan && next == Action.WARM) return
        stopScan()
        if (next == Action.UNSUPPORTED) return finish("mode")
        action = next
        target = result.device
        val warm = next == Action.WARM
        stage(if (warm) "warm" else "connect", if (warm) 23000 else 12000)
        handler.postDelayed({
            guarded {
                link = result.device.connectGatt(context, false, callbacks, BluetoothDevice.TRANSPORT_LE)
                if (link == null) finish("gatt")
            }
        }, if (warm) 3000L else 0L)
    }

    private fun onLink(g: BluetoothGatt, task: () -> Unit) {
        handler.post { guarded { if (g === link && !settling) task() } }
    }

    private fun stateChanged(g: BluetoothGatt, status: Int, state: Int) {
        if (state == BluetoothProfile.STATE_DISCONNECTED && connected && action == Action.WARM) {
            closeLink()
            stage("rescan")
            handler.postDelayed({ guarded { scan(true) } }, 1000)
            return
        }
        if (status != BluetoothGatt.GATT_SUCCESS || state == BluetoothProfile.STATE_DISCONNECTED) {
            return finish("disconnected")
        }
        if (state != BluetoothProfile.STATE_CONNECTED || connected) return
        connected = true
        // Standby transitions by connecting and waiting for the camera to drop the link.
        if (action != Action.WARM) check(g.discoverServices())
    }

    private fun channel(id: UUID): BluetoothGattCharacteristic =
        checkNotNull(link?.getService(OmBleProtocol.SERVICE)?.getCharacteristic(id))

    private fun subscribe(g: BluetoothGatt) {
        if (subscription == channels.size) return send(Request.AUTH)
        val c = channel(channels[subscription])
        check(g.setCharacteristicNotification(c, true))
        val descriptor = checkNotNull(c.getDescriptor(OmBleProtocol.CCCD))
        val value = BluetoothGattDescriptor.ENABLE_NOTIFICATION_VALUE
        if (Build.VERSION.SDK_INT >= 33) {
            check(g.writeDescriptor(descriptor, value) == BluetoothStatusCodes.SUCCESS)
        } else {
            descriptor.value = value
            check(g.writeDescriptor(descriptor))
        }
    }

    private fun write(id: UUID, bytes: ByteArray) {
        check(writing == null)
        writing = id
        val g = checkNotNull(link)
        val c = channel(id)
        val type = BluetoothGattCharacteristic.WRITE_TYPE_DEFAULT
        if (Build.VERSION.SDK_INT >= 33) {
            check(g.writeCharacteristic(c, bytes, type) == BluetoothStatusCodes.SUCCESS)
        } else {
            c.writeType = type
            c.value = bytes
            check(g.writeCharacteristic(c))
        }
    }

    private fun send(request: Request) {
        stage(when (request) {
            Request.AUTH -> "auth"
            Request.POWER -> "power"
            Request.WIFI -> "wifi"
        }, if (request == Request.POWER) 20000 else 10000)
        val next = Exchange(request, secret)
        secret.fill(0)
        exchange = next
        write(OmBleProtocol.COMMAND, next.outgoing())
    }

    private fun received(id: UUID, data: ByteArray) {
        when (id) {
            OmBleProtocol.COMMAND -> check(data.firstOrNull() == 5.toByte())
            OmBleProtocol.RESPONSE -> {
                val current = checkNotNull(exchange)
                current.receive(data)
                current.takeAck()?.let { write(OmBleProtocol.RESPONSE, it) }
            }
        }
    }

    private fun written(id: UUID) {
        check(writing == id)
        writing = null
        val current = checkNotNull(exchange)
        if (id == OmBleProtocol.COMMAND) {
            current.written()
            current.takeAck()?.let { write(OmBleProtocol.RESPONSE, it) }
            return
        }
        check(id == OmBleProtocol.RESPONSE)
        if (!current.accepted()) return finish(if (current.request == Request.AUTH) "denied" else "refused")
        if (current.request == Request.AUTH) {
            return send(if (action == Action.WIFI) Request.WIFI else Request.POWER)
        }
        // Never send both operations. The power-on path starts Wi-Fi itself.
        settling = true
        stage("settle")
        handler.postDelayed({ finish("accepted") }, if (action == Action.WIFI) 5500L else 3000L)
    }

    private val callbacks = object : BluetoothGattCallback() {
        override fun onConnectionStateChange(g: BluetoothGatt, status: Int, newState: Int) =
            onLink(g) { stateChanged(g, status, newState) }

        override fun onServicesDiscovered(g: BluetoothGatt, status: Int) = onLink(g) {
            check(status == BluetoothGatt.GATT_SUCCESS && subscription == 0)
            subscribe(g)
        }

        override fun onDescriptorWrite(g: BluetoothGatt, d: BluetoothGattDescriptor, status: Int) = onLink(g) {
            check(status == BluetoothGatt.GATT_SUCCESS && d.uuid == OmBleProtocol.CCCD)
            check(d.characteristic.uuid == channels[subscription])
            subscription++
            subscribe(g)
        }

        override fun onCharacteristicWrite(g: BluetoothGatt, c: BluetoothGattCharacteristic, status: Int) = onLink(g) {
            check(status == BluetoothGatt.GATT_SUCCESS)
            written(c.uuid)
        }

        override fun onCharacteristicChanged(g: BluetoothGatt, c: BluetoothGattCharacteristic, value: ByteArray) =
            onLink(g) { received(c.uuid, value) }

        @Deprecated("Pre-Android 13 callback")
        override fun onCharacteristicChanged(g: BluetoothGatt, c: BluetoothGattCharacteristic) {
            if (Build.VERSION.SDK_INT >= 33) return
            val bytes = c.value?.copyOf() ?: return
            onLink(g) { received(c.uuid, bytes) }
        }
    }
}
