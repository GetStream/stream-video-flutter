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

/**
 * Hands a push to [BackgroundEngineRunner] inside work the system keeps the process alive for,
 * until Dart has decided about the push: a [JobScheduler] job from Android 8, a started service
 * below, where a background app may still start one. FlutterFire's background isolate is kept
 * alive the same way.
 */
internal object BackgroundPushWork {

    private const val TAG = "StreamBackgroundPush"
    private const val EXTRA_DATA = "io.getstream.video.push.EXTRA_DATA"

    /**
     * The `<meta-data>` an app sets on its `<application>` to change the job id, should it clash
     * with a job id of its own: an integer `android:value`, or a string holding a decimal or `0x`
     * hexadecimal one.
     */
    const val JOB_ID_META_DATA = "io.getstream.video.push.BACKGROUND_JOB_ID"

    /** The job id without the `<meta-data>`. */
    const val DEFAULT_JOB_ID = 0x53564246

    /** How long one push may keep the work before it is let go, decided or not. */
    const val WORK_TIMEOUT_MS = 60_000L

    /** Queues [data] to be run through the registered background handler. */
    fun enqueue(context: Context, data: Map<String, String>) {
        val intent = intentFor(data)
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
    }

    /** The intent [enqueue] hands the work, carrying [data]. */
    fun intentFor(data: Map<String, String>): Intent =
        Intent().putExtra(EXTRA_DATA, Bundle().apply {
            data.forEach { (key, value) -> putString(key, value) }
        })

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
        return when (val value = metaData?.get(JOB_ID_META_DATA)) {
            null -> DEFAULT_JOB_ID
            is Int -> value
            is String -> try {
                Integer.decode(value.trim())
            } catch (error: NumberFormatException) {
                Log.w(TAG, "[jobId] $JOB_ID_META_DATA is not an integer: $value")
                DEFAULT_JOB_ID
            }
            else -> {
                Log.w(TAG, "[jobId] $JOB_ID_META_DATA is not an integer: $value")
                DEFAULT_JOB_ID
            }
        }
    }

    /**
     * Runs one push and calls [onDone] once, when Dart decided about it or after
     * [WORK_TIMEOUT_MS].
     */
    fun run(
        context: Context,
        data: Map<String, String>,
        handler: Handler,
        onDone: () -> Unit,
    ) {
        var done = false
        val timeout = Runnable {
            if (done) return@Runnable
            done = true
            Log.w(TAG, "[run] no decision within $WORK_TIMEOUT_MS ms; letting the work go")
            onDone()
        }
        handler.postDelayed(timeout, WORK_TIMEOUT_MS)
        BackgroundEngineRunner.get(context).run(data) { outcome ->
            if (done) return@run
            done = true
            handler.removeCallbacks(timeout)
            Log.i(TAG, "[run] $outcome")
            onDone()
        }
    }
}

/** Runs the queued pushes one after the other while the job lasts. */
@RequiresApi(Build.VERSION_CODES.O)
class BackgroundPushJobService : JobService() {

    private val handler = Handler(Looper.getMainLooper())
    private var stopped = false

    override fun onStartJob(params: JobParameters): Boolean {
        stopped = false
        handler.post { next(params) }
        return true
    }

    /**
     * Takes the next push, if any. Once the queue is empty the system finishes the job by itself,
     * so [jobFinished] is never called here.
     */
    private fun next(params: JobParameters) {
        if (stopped) return
        val work = try {
            params.dequeueWork()
        } catch (error: Exception) {
            null
        } ?: return

        BackgroundPushWork.run(this, BackgroundPushWork.dataOf(work.intent), handler) {
            if (stopped) return@run
            try {
                params.completeWork(work)
            } catch (error: Exception) {
                Log.w("StreamBackgroundPush", "[completeWork] the job is gone", error)
                return@run
            }
            next(params)
        }
    }

    /**
     * The system stopped the job. Its waiting pushes are dropped rather than rescheduled: by the
     * time the job ran again, their calls would have stopped ringing.
     */
    override fun onStopJob(params: JobParameters): Boolean {
        stopped = true
        return false
    }
}

/**
 * Runs the pushes it is started with, below Android 8. A started service keeps the process but
 * not the CPU, so each push holds a wake lock until it is decided, as a job's work does. The
 * service stops once no push is left in flight.
 */
class BackgroundPushService : Service() {

    private val handler = Handler(Looper.getMainLooper())
    private var inFlight = 0

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        inFlight++
        val wakeLock = (getSystemService(Context.POWER_SERVICE) as PowerManager)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, WAKE_LOCK_TAG)
            .apply {
                setReferenceCounted(false)
                acquire(BackgroundPushWork.WORK_TIMEOUT_MS)
            }
        BackgroundPushWork.run(this, BackgroundPushWork.dataOf(intent), handler) {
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
