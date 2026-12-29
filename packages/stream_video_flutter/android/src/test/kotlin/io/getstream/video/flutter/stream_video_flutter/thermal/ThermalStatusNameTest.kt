package io.getstream.video.flutter.stream_video_flutter.thermal

import android.os.PowerManager
import org.junit.jupiter.api.Assertions.assertEquals
import org.junit.jupiter.api.Assertions.assertNull
import org.junit.jupiter.api.Test

class ThermalStatusNameTest {

    @Test
    fun `names every PowerManager thermal status`() {
        val names = listOf(
            PowerManager.THERMAL_STATUS_NONE,
            PowerManager.THERMAL_STATUS_LIGHT,
            PowerManager.THERMAL_STATUS_MODERATE,
            PowerManager.THERMAL_STATUS_SEVERE,
            PowerManager.THERMAL_STATUS_CRITICAL,
            PowerManager.THERMAL_STATUS_EMERGENCY,
            PowerManager.THERMAL_STATUS_SHUTDOWN,
        ).map(::thermalStatusName)

        assertEquals(
            listOf("none", "light", "moderate", "severe", "critical", "emergency", "shutdown"),
            names,
        )
    }

    @Test
    fun `has no name for an unknown status`() {
        assertNull(thermalStatusName(42))
    }
}
