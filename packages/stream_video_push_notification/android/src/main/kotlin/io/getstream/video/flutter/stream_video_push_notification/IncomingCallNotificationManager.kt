package io.getstream.video.flutter.stream_video_push_notification

import android.annotation.SuppressLint
import android.app.Notification
import android.content.Context
import android.graphics.Bitmap
import android.os.Bundle
import androidx.core.app.NotificationManagerCompat
import coil.target.Target
import io.getstream.video.flutter.stream_video_push_notification.core.CallPayloadMapper
import io.getstream.video.flutter.stream_video_push_notification.notification.CallImageLoader
import io.getstream.video.flutter.stream_video_push_notification.notification.IncomingCallNotificationBuilder
import io.getstream.video.flutter.stream_video_push_notification.notification.MissedCallNotificationBuilder
import io.getstream.video.flutter.stream_video_push_notification.notification.NotificationChannels
import io.getstream.video.flutter.stream_video_push_notification.notification.NotificationIds
import io.getstream.video.flutter.stream_video_push_notification.notification.RingtonePlayer
import io.getstream.video.flutter.stream_video_push_notification.notification.SafeTarget

/**
 * Posts and clears the incoming and missed-call notifications and owns the ringtone of the call
 * that currently rings. Each call has its own notification content and its own avatar load.
 */
internal class IncomingCallNotificationManager(
    private val context: Context,
    private val ringtone: RingtonePlayer,
    private val incomingBuilder: IncomingCallNotificationBuilder =
        IncomingCallNotificationBuilder(context),
    private val missedBuilder: MissedCallNotificationBuilder =
        MissedCallNotificationBuilder(context),
    private val loadCircleImage: (Context, String, Map<String, String>, Target) -> Unit =
        CallImageLoader::loadCircle,
) {

    /**
     * The incoming call notification of the call that rings, which
     * [IncomingCallNotificationService] posts as its foreground service notification.
     */
    internal var currentIncomingNotification: IncomingCallNotification? = null
        private set

    /**
     * The id of the incoming notification [IncomingCallNotificationService] is still to post. Its
     * avatar is not posted before then, since the service posts the current notification anyway.
     */
    private var servicePostPendingId: Int? = null

    /** Avatar loads still running, by notification id. */
    private val incomingAvatarTargets = mutableMapOf<Int, SafeTarget>()
    private val missedAvatarTargets = mutableMapOf<Int, SafeTarget>()

    private val notificationManager get() = NotificationManagerCompat.from(context)

    /**
     * Makes the incoming notification for the call in [data] the current one and rings:
     * from [IncomingCallNotificationService] where it can run in the foreground, which then posts
     * the notification, and here otherwise, after posting it. Nothing rings when notifications or
     * the incoming channel are turned off.
     */
    @SuppressLint("MissingPermission")
    fun showIncomingNotification(data: Bundle) {
        val content = incomingBuilder.build(data)
        val notification = IncomingCallNotification(content.id, content.notification)

        // A ring that arrives before the ringing service posted the previous one takes the service
        // over, so the previous ring's notification is posted here instead.
        currentIncomingNotification
            ?.takeIf { it.id == servicePostPendingId && it.id != content.id }
            ?.let { notificationManager.notify(it.id, it.notification) }
        currentIncomingNotification = notification

        // Every post redraws the heads-up, and a second one while it slides in makes it blink, so
        // the notification is not posted here as well when the ringing service posts it.
        val ringsFromService = NotificationChannels.isIncomingEnabled(context) &&
            IncomingCallNotificationService.startRinging(context, data)
        servicePostPendingId = if (ringsFromService) content.id else null
        if (!ringsFromService) {
            notificationManager.notify(content.id, notification.notification)
            if (NotificationChannels.isIncomingEnabled(context)) ringtone.play(data)
        }

        content.avatarUrl?.let { url ->
            // A cached avatar loads before this returns, so before the ringing service posts.
            loadAvatar(incomingAvatarTargets, content.id, url, data) { bitmap ->
                val withAvatar = content.withAvatar(bitmap)
                if (currentIncomingNotification?.id == content.id) {
                    currentIncomingNotification = IncomingCallNotification(content.id, withAvatar)
                }
                if (servicePostPendingId != content.id) {
                    notificationManager.notify(content.id, withAvatar)
                }
            }
        }
    }

    /**
     * Posts the current incoming notification, for [IncomingCallNotificationService] when it could
     * not post it as its foreground service notification.
     */
    @SuppressLint("MissingPermission")
    internal fun postCurrentIncomingNotification() {
        servicePostPendingId = null
        val current = currentIncomingNotification ?: return
        notificationManager.notify(current.id, current.notification)
    }

    /** Whether [IncomingCallNotificationService] is still to post notification [id]. */
    internal fun isServicePostPending(id: Int): Boolean = servicePostPendingId == id

    /**
     * Records that [IncomingCallNotificationService] posted the current incoming notification, so
     * an avatar that loads from now on is posted here.
     */
    internal fun onIncomingNotificationPostedByService() {
        servicePostPendingId = null
    }

    /**
     * Removes the incoming notification of the call in [data] and closes the full-screen activity
     * if it shows this call. The ringtone and the ringing service stop only when this call owns
     * them.
     */
    fun clearIncomingNotification(data: Bundle, isAccepted: Boolean) {
        val notificationId = NotificationIds.incoming(data)

        // The ringtone and the ringing service are shared by every incoming call, so they may only
        // be torn down for the call that currently owns them. A second call arriving while the
        // first still rings takes them over, and clearing the first one then has to leave them be.
        val current = currentIncomingNotification
        if (current == null || current.id == notificationId) {
            ringtone.stop()
            currentIncomingNotification = null
            servicePostPendingId = null
            // Covers accept, decline, ended and timeout, so the ringing foreground service never
            // outlives the notification it was started for.
            IncomingCallNotificationService.stopService(context)
        }

        // Closes the full-screen screen only if it shows this call.
        context.sendBroadcast(
            IncomingCallActivity.getIntentEnded(
                context,
                CallPayloadMapper.fromBundle(data).id,
                isAccepted,
            ),
        )

        notificationManager.cancel(notificationId)
        incomingAvatarTargets.remove(notificationId)?.isCancelled = true
    }

    /** Posts the missed-call notification of the call in [data], unless the call asks for none. */
    @SuppressLint("MissingPermission")
    fun showMissCallNotification(data: Bundle) {
        val content = missedBuilder.build(data) ?: return
        notificationManager.notify(content.id, content.notification)

        content.avatarUrl?.let { url ->
            loadAvatar(missedAvatarTargets, content.id, url, data) { bitmap ->
                notificationManager.notify(content.id, content.withAvatar(bitmap))
            }
        }
    }

    fun clearMissCallNotification(data: Bundle) {
        val notificationId = NotificationIds.missed(data)
        notificationManager.cancel(notificationId)
        missedAvatarTargets.remove(notificationId)?.isCancelled = true
    }

    /** Rings from [IncomingCallNotificationService], once it is in the foreground. */
    internal fun playIncomingCallSound(data: Bundle) {
        ringtone.play(data)
    }

    /**
     * Loads [url] for notification [id], cancelling a load still running for that id. The load is
     * forgotten once it finishes.
     */
    private fun loadAvatar(
        targets: MutableMap<Int, SafeTarget>,
        id: Int,
        url: String,
        data: Bundle,
        onLoaded: (Bitmap) -> Unit,
    ) {
        targets.remove(id)?.isCancelled = true
        lateinit var target: SafeTarget
        // Not Map.remove(key, value), which a MutableMap only has from API 24.
        target = SafeTarget(onLoaded, onFinished = {
            if (targets[id] === target) targets.remove(id)
        })
        targets[id] = target
        loadCircleImage(context, url, CallImageLoader.headers(data), target)
    }
}

internal data class IncomingCallNotification(val id: Int, val notification: Notification)
