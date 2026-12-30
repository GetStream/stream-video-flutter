package io.getstream.video.flutter.stream_video_push_notification.notification

import android.os.Bundle
import io.getstream.video.flutter.stream_video_push_notification.IncomingCallConstants
import io.getstream.video.flutter.stream_video_push_notification.core.CallPayloadMapper

/** The notification ids of a call, read from its Bundle. */
internal object NotificationIds {

    private const val FALLBACK_CALL_ID = "stream_video_call"

    /** The hash of the call id, or of `stream_video_call` without one. */
    fun incoming(data: Bundle): Int =
        data.getString(IncomingCallConstants.EXTRA_CALL_ID, FALLBACK_CALL_ID).hashCode()

    /**
     * The missed-call notification id the call carries, or the hash of `missing_` and the call's
     * cid, or its id without a cid, when it carries none. The app's client and the background
     * engine's can both report the same missed call, each under a call id of its own: sharing the
     * cid's id, the second notification replaces the first.
     */
    fun missed(data: Bundle): Int =
        if (data.containsKey(IncomingCallConstants.EXTRA_CALL_MISSED_CALL_ID)) {
            data.getInt(IncomingCallConstants.EXTRA_CALL_MISSED_CALL_ID)
        } else {
            val call = CallPayloadMapper.fromBundle(data).callCid
                ?: data.getString(IncomingCallConstants.EXTRA_CALL_ID, FALLBACK_CALL_ID)
            "missing_$call".hashCode()
        }
}
