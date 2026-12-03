package io.getstream.video.flutter.stream_video_push_notification.background

import android.app.Service
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.app.job.JobWorkItem
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import androidx.annotation.RequiresApi
import io.getstream.video.flutter.stream_video_push_notification.messaging.StreamPushRouter

/**
 * Hands a push to [BackgroundEngineRunner] inside work the system keeps the process alive for,
 * until Dart has decided about the push: a [JobScheduler] job from Android 8, a started service
 * below, where a background app may still start one. FlutterFire's background isolate is kept
 * alive the same way.
 */
internal object BackgroundPushWork {

    const val TAG = "StreamBackgroundPush"
    private const val EXTRA_DATA = "io.getstream.video.push.EXTRA_DATA"
    private const val EXTRA_CLAIM = "io.getstream.video.push.EXTRA_CLAIM"

    /**
     * The `<meta-data>` an app sets on its `<application>`, with an integer `android:value`, to
     * change the job id should it clash with a job id of its own.
     */
    const val JOB_ID_META_DATA = "io.getstream.video.push.BACKGROUND_JOB_ID"

    /** The job id without the `<meta-data>`. */
    const val DEFAULT_JOB_ID = 0x53564246

    /**
     * How long one push may hold a wake lock below Android 8: the runner decides every push
     * within its handshake and decision timeouts, 40 s at most.
     */
    const val WAKE_LOCK_TIMEOUT_MS = 45_000L

    private class Waiting(val data: Map<String, String>, val claim: Long?)

    /** The pushes [enqueue]d in this process and not run yet. Main thread only. */
    private val waiting = mutableListOf<Waiting>()

    /**
     * Queues [data] to be run through the registered background handler, under the [claim] the
     * router took it on with. A push that cannot be queued is released to the app's own handler.
     */
    fun enqueue(context: Context, data: Map<String, String>, claim: Long? = null) {
        val intent = intentFor(data, claim)
        val queued = Waiting(data, claim)
        waiting += queued
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val scheduler = context.getSystemService(JobScheduler::class.java)
                val job = JobInfo.Builder(
                    jobId(context),
                    ComponentName(context, BackgroundPushJobService::class.java),
                ).setOverrideDeadline(0).build()
                scheduler.enqueue(job, JobWorkItem(intent))
            } else {
                context.startService(intent.setClass(context, BackgroundPushService::class.java))
            }
        } catch (error: Exception) {
            Log.w(TAG, "[enqueue] could not queue the push", error)
            waiting.remove(queued)
            resolve(data, PushOutcome.Released("could not queue the push: ${error.message}"), claim)
        }
    }

    /**
     * Releases the pushes queued and not run yet, to the app's own handler: the job that would
     * run them was stopped, and the system hands a stopping job no more work.
     */
    fun releaseWaiting(reason: String) {
        val released = waiting.toList()
        waiting.clear()
        released.forEach { resolve(it.data, PushOutcome.Released(reason), it.claim) }
    }

    /** The intent [enqueue] hands the work, carrying [data] and its [claim]. */
    fun intentFor(data: Map<String, String>, claim: Long? = null): Intent =
        Intent().putExtra(EXTRA_DATA, Bundle().apply {
            data.forEach { (key, value) -> putString(key, value) }
        }).apply { if (claim != null) putExtra(EXTRA_CLAIM, claim) }

    /** The claim an [enqueue]d intent carries, if any. */
    fun claimOf(intent: Intent?): Long? =
        intent?.takeIf { it.hasExtra(EXTRA_CLAIM) }?.getLongExtra(EXTRA_CLAIM, 0L)

    /** The push data an [enqueue]d intent carries. */
    fun dataOf(intent: Intent?): Map<String, String> {
        val bundle = intent?.getBundleExtra(EXTRA_DATA) ?: return emptyMap()
        return bundle.keySet().mapNotNull { key -> bundle.getString(key)?.let { key to it } }.toMap()
    }

    fun jobId(context: Context): Int {
        val metaData = try {
            @Suppress("DEPRECATION")
            context.packageManager
                .getApplicationInfo(context.packageName, PackageManager.GET_META_DATA)
                .metaData
        } catch (error: PackageManager.NameNotFoundException) {
            null
        }
        val value = metaData?.get(JOB_ID_META_DATA) ?: return DEFAULT_JOB_ID
        if (value is Int) return value
        Log.w(
            TAG,
            "[jobId] $JOB_ID_META_DATA is not an integer, using $DEFAULT_JOB_ID: $value",
        )
        return DEFAULT_JOB_ID
    }

    /**
     * Runs one push, taken on under [claim], and calls [onDone] once, when Dart decided about it
     * or the runner gave up waiting, within its handshake and decision timeouts. A push already
     * left to the app's own handler is not run.
     */
    fun run(context: Context, data: Map<String, String>, claim: Long? = null, onDone: () -> Unit) {
        waiting.indexOfFirst { it.data == data && it.claim == claim }
            .takeIf { it >= 0 }?.let { waiting.removeAt(it) }
        val callCid = data["call_cid"]
        val claims = StreamPushRouter.claims()
        if (callCid != null && claims.isReleased(data["type"], callCid, claim)) {
            Log.i(TAG, "[run] the app handles ${data["type"]} for $callCid itself")
            onDone()
            return
        }
        if (callCid != null) claims.started(data["type"], callCid, claim)

        var done = false
        BackgroundEngineRunner.get(context).run(data) { outcome ->
            when (outcome) {
                is PushOutcome.Decided -> Log.i(TAG, "[run] $outcome")
                is PushOutcome.Released, is PushOutcome.Undecided -> Log.w(TAG, "[run] $outcome")
            }
            // Tells the app's own Firebase handler, should it ask, whether the push is left to it.
            resolve(data, outcome, claim)
            if (!done) {
                done = true
                onDone()
            }
        }
    }

    /** Settles the [claim] of the push in [data], if the router took it on. */
    fun resolve(data: Map<String, String>, outcome: PushOutcome, claim: Long? = null) {
        data["call_cid"]?.let { StreamPushRouter.claims().resolve(data["type"], it, outcome, claim) }
    }
}

/** Runs the queued pushes one after the other while the job lasts. */
@RequiresApi(Build.VERSION_CODES.O)
internal class BackgroundPushJobService : JobService() {

    private val handler = Handler(Looper.getMainLooper())

    /**
     * The parameters `onStartJob` got for the job running now, or null once the system stopped
     * it. A push of a stopped job that is decided later, even after the next job started, touches
     * neither job. `onStopJob` gets its own copy of the parameters over binder, so it is not
     * compared with this: only one run of the job is active at a time.
     */
    private var running: JobParameters? = null

    override fun onStartJob(params: JobParameters): Boolean {
        running = params
        handler.post { next(params) }
        return true
    }

    /**
     * Takes the next push, if any. Once the queue is empty the system finishes the job by itself,
     * so [jobFinished] is never called here.
     */
    private fun next(params: JobParameters) {
        if (running !== params) return
        val work = try {
            params.dequeueWork()
        } catch (error: Exception) {
            Log.w(BackgroundPushWork.TAG, "[dequeueWork] the job is gone", error)
            null
        } ?: return

        val intent = work.intent
        BackgroundPushWork.run(
            this,
            BackgroundPushWork.dataOf(intent),
            BackgroundPushWork.claimOf(intent),
        ) {
            if (running !== params) return@run
            try {
                params.completeWork(work)
            } catch (error: Exception) {
                Log.w(BackgroundPushWork.TAG, "[completeWork] the job is gone", error)
                return@run
            }
            next(params)
        }
    }

    /**
     * The system stopped the job. The pushes it had not started are released rather than
     * rescheduled, so the app's own handler, if it waits for one, handles it now: by the time the
     * job ran again, their calls would have stopped ringing. The push Dart is running keeps
     * running in the engine, which settles it.
     *
     * Answering false reschedules nothing: `JobSchedulerService.onJobCompletedLocked` builds no
     * rescheduled job, so `JobStatus.stopTrackingJobLocked(null)` discards the work the job still
     * holds rather than handing it to a later job. The work is redelivered only when the system
     * reschedules the job anyway, as when the process dies while a push runs.
     */
    override fun onStopJob(params: JobParameters): Boolean {
        running = null
        BackgroundPushWork.releaseWaiting("the job was stopped")
        return false
    }
}

/**
 * Runs the pushes it is started with, below Android 8. A started service keeps the process but
 * not the CPU, so each push holds a wake lock until it is decided, as a job's work does. The
 * service stops once no push is left in flight.
 */
internal class BackgroundPushService : Service() {

    private var inFlight = 0

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        inFlight++
        val wakeLock = (getSystemService(Context.POWER_SERVICE) as PowerManager)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, WAKE_LOCK_TAG)
            .apply {
                setReferenceCounted(false)
                acquire(BackgroundPushWork.WAKE_LOCK_TIMEOUT_MS)
            }
        BackgroundPushWork.run(
            this,
            BackgroundPushWork.dataOf(intent),
            BackgroundPushWork.claimOf(intent),
        ) {
            if (wakeLock.isHeld) wakeLock.release()
            inFlight--
            if (inFlight == 0) stopSelf()
        }
        return START_NOT_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private companion object {
        const val WAKE_LOCK_TAG = "StreamVideo:BackgroundPush"
    }
}
