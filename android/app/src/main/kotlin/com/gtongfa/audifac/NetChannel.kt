package com.gtongfa.audifac

import android.content.Context
import android.net.wifi.WifiManager
import android.os.PowerManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * `audifac/net`:
 * - multicastLock(bool): Wi-Fi multicast lock for finding Cast / DLNA devices
 *   (many phones drop multicast packets without it);
 * - castLock(bool): keeps the CPU and Wi-Fi awake while casting. The phone
 *   serves the files and moves the TV's queue on, and nothing plays locally
 *   to keep it awake: with the screen off it would sleep, and the TV would
 *   stop after the current song.
 */
object NetChannel {
    private var lock: WifiManager.MulticastLock? = null
    private var wake: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null

    fun register(context: Context, messenger: BinaryMessenger) {
        val app = context.applicationContext
        MethodChannel(messenger, "audifac/net").setMethodCallHandler { call, result ->
            when (call.method) {
                "multicastLock" -> {
                    val on = call.arguments as? Boolean ?: false
                    val wifi = app.getSystemService(Context.WIFI_SERVICE) as WifiManager
                    if (on) {
                        if (lock == null) lock = wifi.createMulticastLock("audifac-cast").apply { setReferenceCounted(false) }
                        lock?.acquire()
                    } else {
                        lock?.release()
                    }
                    result.success(null)
                }
                "castLock" -> {
                    val on = call.arguments as? Boolean ?: false
                    if (on) {
                        if (wake == null) {
                            val power = app.getSystemService(Context.POWER_SERVICE) as PowerManager
                            wake = power.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "audifac:cast").apply { setReferenceCounted(false) }
                        }
                        if (wifiLock == null) {
                            val wifi = app.getSystemService(Context.WIFI_SERVICE) as WifiManager
                            @Suppress("DEPRECATION") // Still honoured; LOW_LATENCY needs the screen on.
                            wifiLock = wifi.createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "audifac:cast").apply { setReferenceCounted(false) }
                        }
                        // A safety limit: renewed while casting goes on.
                        wake?.acquire(CAST_LOCK_MS)
                        wifiLock?.acquire()
                    } else {
                        if (wake?.isHeld == true) wake?.release()
                        if (wifiLock?.isHeld == true) wifiLock?.release()
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Wake lock timeout (Dart renews it every few minutes while casting). */
    private const val CAST_LOCK_MS = 15 * 60 * 1000L
}
