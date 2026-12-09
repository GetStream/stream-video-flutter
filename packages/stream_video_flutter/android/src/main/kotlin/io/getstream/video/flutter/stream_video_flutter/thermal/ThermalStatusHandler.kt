package io.getstream.video.flutter.stream_video_flutter.thermal

import android.content.Context
import android.os.Build
import android.os.PowerManager
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Reports the device's thermal status to Dart, as the name of a
 * `DeviceThermalStatus` value.
 *
 * The status is only known from Android 10 (API 29); before that the current
 * status is null and no changes are sent.
 */
internal class ThermalStatusHandler(
    context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private val powerManager =
        context.applicationContext.getSystemService(Context.POWER_SERVICE) as? PowerManager

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL)

    // A PowerManager.OnThermalStatusChangedListener, which needs API 29.
    private var listener: Any? = null

    fun start() {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    fun stop() {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        removeListener()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getThermalStatus" -> result.success(currentStatus())
            else -> result.notImplemented()
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        addListener(events)
    }

    override fun onCancel(arguments: Any?) {
        removeListener()
    }

    private fun currentStatus(): String? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        val powerManager = powerManager ?: return null
        return thermalStatusName(powerManager.currentThermalStatus)
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun addListener(events: EventChannel.EventSink) {
        val powerManager = powerManager ?: return
        removeListener()
        // Called on the main thread, where the event sink has to be used.
        val listener = PowerManager.OnThermalStatusChangedListener { status ->
            thermalStatusName(status)?.let(events::success)
        }
        powerManager.addThermalStatusListener(listener)
        this.listener = listener
    }

    private fun removeListener() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        val listener = listener as? PowerManager.OnThermalStatusChangedListener ?: return
        powerManager?.removeThermalStatusListener(listener)
        this.listener = null
    }

    companion object {
        const val METHOD_CHANNEL = "stream_video_flutter/thermal"
        const val EVENT_CHANNEL = "stream_video_flutter/thermal/events"
    }
}

/**
 * The name of the `DeviceThermalStatus` for a [PowerManager] thermal status,
 * or null for a status this version doesn't know.
 */
internal fun thermalStatusName(status: Int): String? = when (status) {
    PowerManager.THERMAL_STATUS_NONE -> "none"
    PowerManager.THERMAL_STATUS_LIGHT -> "light"
    PowerManager.THERMAL_STATUS_MODERATE -> "moderate"
    PowerManager.THERMAL_STATUS_SEVERE -> "severe"
    PowerManager.THERMAL_STATUS_CRITICAL -> "critical"
    PowerManager.THERMAL_STATUS_EMERGENCY -> "emergency"
    PowerManager.THERMAL_STATUS_SHUTDOWN -> "shutdown"
    else -> null
}
