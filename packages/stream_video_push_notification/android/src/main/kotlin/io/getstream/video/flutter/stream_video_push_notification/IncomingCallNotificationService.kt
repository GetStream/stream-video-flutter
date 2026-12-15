package io.getstream.video.flutter.stream_video_push_notification

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Bundle
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import io.getstream.video.flutter.stream_video_push_notification.core.RingingComponents
import io.getstream.video.flutter.stream_video_push_notification.notification.NotificationChannels
import io.getstream.video.flutter.stream_video_push_notification.notification.NotificationIds

class IncomingCallNotificationService : Service() {

    companion object {

        private const val TAG = "IncomingCallService"

        /** The id of the notification [stopWithoutRinging] promotes with and removes at once. */
        internal const val STOP_NOTIFICATION_ID = 0x5354_0001

        /**
         * Runs this service in the foreground for the incoming call ringing window, and rings from
         * there once the service is actually in the foreground.
         *
         * Android 17 mutes background audio unless the app has a visible activity or is running a
         * foreground service that is not of type `SHORT_SERVICE`, so the ringtone of a push
         * delivered incoming call is silently dropped without one. Below Android 17 nothing
         * changes: this returns false and the caller keeps ringing the way it always has.
         *
         * @return true when the caller must neither post the incoming notification nor play the
         * ringtone because this service took both over, false when it still has to.
         */
        fun startRinging(context: Context, data: Bundle): Boolean {
            if (Build.VERSION.SDK_INT < IncomingCallConstants.SDK_INT_CINNAMON_BUN) return false

            val intent = Intent(context, IncomingCallNotificationService::class.java).apply {
                action = IncomingCallConstants.ACTION_CALL_RINGING
                putExtra(IncomingCallConstants.EXTRA_CALL_INCOMING_DATA, data)
            }
            return try {
                ContextCompat.startForegroundService(context, intent)
                true
            } catch (error: Exception) {
                // Background start can be refused, e.g. when the push was downgraded from high
                // priority. Ringing without a foreground service is better than not ringing.
                Log.e(TAG, "Could not start the ringing foreground service", error)
                false
            }
        }

        fun stopService(context: Context) {
            if (runningInstance == null) return

            val intent = Intent(context, IncomingCallNotificationService::class.java)
            context.stopService(intent)
        }

        /** The running service, so [stopService] only stops one that runs. */
        @Volatile
        private var runningInstance: IncomingCallNotificationService? = null

        /** Whether the ringing service reached the foreground. */
        @Volatile
        private var isRingingForeground: Boolean = false
    }

    private val incomingCallNotificationManager: IncomingCallNotificationManager
        get() = RingingComponents.get(applicationContext).notifications


    override fun onCreate() {
        super.onCreate()
        runningInstance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == IncomingCallConstants.ACTION_CALL_RINGING) {
            val data = intent.getBundleExtra(IncomingCallConstants.EXTRA_CALL_INCOMING_DATA)
            if (data == null) {
                incomingCallNotificationManager.postCurrentIncomingNotification()
                stopWithoutRinging()
                return START_NOT_STICKY
            }
            // This start is delivered asynchronously, so the call may already have been
            // accepted, declined or cancelled by now. Ringing then would start a ringtone with no
            // notification and no service left to stop it.
            val current = incomingCallNotificationManager.currentIncomingNotification
            if (current == null) {
                Log.w(TAG, "Incoming call notification is already gone, not ringing")
                stopWithoutRinging()
                return START_NOT_STICKY
            }
            // A newer ring took over before this start ran. While that ring's own start is still
            // coming, it promotes the service and rings, and promoting here as well would post its
            // notification twice. Otherwise the newer ring rings from the manager and this is the
            // only start, which still has to promote: a service started in the foreground that
            // stops or times out before startForeground crashes the app.
            if (current.id != NotificationIds.incoming(data)) {
                if (!incomingCallNotificationManager.isServicePostPending(current.id) &&
                    !startRingingForeground()
                ) {
                    stopSelf()
                }
                return START_NOT_STICKY
            }
            // Ring either way: when the foreground service could not be started the playback may
            // still be muted by the system, but that is no worse than not attempting it at all.
            val inForeground = startRingingForeground()
            incomingCallNotificationManager.playIncomingCallSound(data)
            if (!inForeground) {
                // The notification was left to this service, so it is not on screen yet.
                incomingCallNotificationManager.postCurrentIncomingNotification()
                stopSelf()
            }
            return START_NOT_STICKY
        }
        // Any other start has nothing to run; the service only stays up while it rings.
        stopSelfUnlessRinging()
        return START_NOT_STICKY
    }

    private fun stopSelfUnlessRinging() {
        if (!isRingingForeground) stopSelf()
    }

    /**
     * Stops a ringing start that has nothing to ring. The service was started in the foreground,
     * and one that stops before [startForeground] is reported by Android as a crash of the app, so
     * it promotes with a bare notification first and removes it again at once.
     */
    private fun stopWithoutRinging() {
        try {
            // A start without data may come before any ring created the channel, and a foreground
            // notification on a missing channel crashes the app as well.
            NotificationChannels.ensureCreated(this, null, null)
            val notification = NotificationCompat.Builder(this, NotificationChannels.INCOMING_ID)
                .setSmallIcon(R.drawable.ic_accept)
                .setSilent(true)
                .build()
            ServiceCompat.startForeground(
                this,
                STOP_NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_PHONE_CALL,
            )
            ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        } catch (error: Exception) {
            Log.e(TAG, "Could not move the ringing service to the foreground to stop it", error)
        }
        stopSelf()
    }

    /**
     * Posts the incoming call notification as the foreground service notification.
     *
     * `phoneCall` is used because Android 17 only requires the type not to be `SHORT_SERVICE`, and
     * its prerequisites (`FOREGROUND_SERVICE_PHONE_CALL` and `MANAGE_OWN_CALLS`) are declared by
     * this package.
     *
     * Note this does not give the service while-in-use capabilities, which apps targeting API 37
     * additionally need: those are granted by how a service is started, not by its type, and a
     * service started from an incoming push is started neither while visible nor from a user
     * interaction. Covering that case needs Telecom system delegation (`CallsManager.addCall`).
     *
     * Promotes once. Each [startForeground] posts the notification again, which makes the heads-up
     * redraw while it slides in, and promoting again once Telecom holds the call does not grant
     * those capabilities either. The notification is not posted before this for the same reason.
     */
    internal fun startRingingForeground(): Boolean {
        val notification = incomingCallNotificationManager.currentIncomingNotification
        if (notification == null) {
            Log.w(TAG, "No incoming call notification to run the ringing service with")
            return false
        }
        return try {
            ServiceCompat.startForeground(
                this,
                notification.id,
                notification.notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_PHONE_CALL,
            )
            isRingingForeground = true
            incomingCallNotificationManager.onIncomingNotificationPostedByService()
            true
        } catch (error: Exception) {
            Log.e(TAG, "Could not move the ringing service to the foreground", error)
            false
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        runningInstance = null
        isRingingForeground = false
        // Do not destroy the notification manager here; it's a shared singleton.
        // Stopping it would silence the ringtone unintentionally. It is properly cleaned up elsewhere.
    }

    override fun onBind(p0: Intent?): IBinder? {
        return null
    }

    // No onTaskRemoved: removing the app from recents is not an answer to the call. The ring goes
    // on, with its notification, until the user accepts or declines it, the ring times out or the
    // call ends, each through the RingingController, which stops this service.
}
