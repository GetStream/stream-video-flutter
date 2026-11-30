package io.getstream.video.flutter.stream_video_push_notification.background

import android.content.Context
import androidx.test.core.app.ApplicationProvider
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner

/** Pins which stored handles count as a registered handler. */
@RunWith(RobolectricTestRunner::class)
class BackgroundHandlerStoreTest {

    private val context: Context get() = ApplicationProvider.getApplicationContext()
    private val preferences
        get() = context.getSharedPreferences("background-test", Context.MODE_PRIVATE)

    private var versionCode = 7L
    private val store by lazy { BackgroundHandlerStore(preferences) { versionCode } }

    @Before
    fun clearPreferences() {
        preferences.edit().clear().commit()
    }

    @Test
    fun `nothing is registered before a save`() {
        assertNull(store.load())
    }

    @Test
    fun `the saved handles are loaded back`() {
        store.save(BackgroundHandles(dispatcher = 1, factory = 5_000_000_000, onDispose = 3))

        assertEquals(BackgroundHandles(1, 5_000_000_000, 3), store.load())
    }

    @Test
    fun `a save without onDispose drops one saved before`() {
        store.save(BackgroundHandles(1, 2, 3))
        store.save(BackgroundHandles(1, 2, null))

        assertEquals(BackgroundHandles(1, 2, null), store.load())
    }

    @Test
    fun `handles saved by another version of the app count as none`() {
        store.save(BackgroundHandles(1, 2, 3))

        versionCode = 8
        assertNull(store.load())

        store.save(BackgroundHandles(4, 5, null))
        assertEquals(BackgroundHandles(4, 5, null), store.load())
    }

    @Test
    fun `clear forgets the handles`() {
        store.save(BackgroundHandles(1, 2, 3))
        store.clear()

        assertNull(store.load())
    }
}
