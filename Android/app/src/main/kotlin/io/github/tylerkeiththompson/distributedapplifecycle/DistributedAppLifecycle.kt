package io.github.tylerkeiththompson.distributedapplifecycle

import android.app.Activity
import android.app.Application
import android.content.ComponentCallbacks2
import android.content.res.Configuration
import android.os.Bundle
import android.os.Looper
import java.util.WeakHashMap

/**
 * Forwards the application's lifecycle callbacks to DistributedAppLifecycle's Swift listeners.
 *
 * Call [install] from `Application.onCreate`, after loading the Swift library that links
 * `AndroidListeners`. From then on every activity's callbacks reach its
 * `@DistributedActivityDelegate` listeners, and the application's reach its
 * `@DistributedAndroidApplicationDelegate` listeners. Copy this file into the app as it is: its
 * package and names are those of the JNI functions in `AndroidListeners`.
 */
object DistributedAppLifecycle {
    // Each activity's number, which tells the Swift side's listeners of one activity from
    // another's. Weak, so an activity Android never destroyed doesn't stay alive here.
    private val ids = WeakHashMap<Activity, Long>()
    private var lastId = 0L
    private var installed = false

    /**
     * Registers the callbacks with [application] and tells the application listeners it is being
     * created. A second call does nothing. Call it on the main thread, from `Application.onCreate`.
     *
     * @throws IllegalStateException when called on another thread.
     */
    fun install(application: Application) {
        // Checked before anything else: the Swift listeners run on the main actor, which the Swift
        // side asserts, and every other call into it comes from callbacks Android delivers on the
        // main thread.
        check(Looper.myLooper() == Looper.getMainLooper()) { "DistributedAppLifecycle.install must be called on the main thread" }
        if (installed) return
        installed = true
        application.registerActivityLifecycleCallbacks(activityCallbacks)
        application.registerComponentCallbacks(componentCallbacks)
        onCreate()
    }

    private fun id(activity: Activity): Long = ids.getOrPut(activity) { ++lastId }

    private val activityCallbacks = object : Application.ActivityLifecycleCallbacks {
        override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) =
            onActivityCreated(id(activity), activity.javaClass.name, savedInstanceState)

        override fun onActivityStarted(activity: Activity) = onActivityStarted(id(activity), activity.javaClass.name)

        override fun onActivityResumed(activity: Activity) = onActivityResumed(id(activity), activity.javaClass.name)

        override fun onActivityPaused(activity: Activity) = onActivityPaused(id(activity), activity.javaClass.name)

        override fun onActivityStopped(activity: Activity) = onActivityStopped(id(activity), activity.javaClass.name)

        override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) =
            onActivitySaveInstanceState(id(activity), activity.javaClass.name, outState)

        override fun onActivityDestroyed(activity: Activity) {
            onActivityDestroyed(id(activity), activity.javaClass.name)
            ids.remove(activity)
        }
    }

    private val componentCallbacks = object : ComponentCallbacks2 {
        override fun onTrimMemory(level: Int) = DistributedAppLifecycle.onTrimMemory(level)

        @Deprecated("Android's own deprecation; the Swift listeners still hear it while Android sends it.")
        override fun onLowMemory() = DistributedAppLifecycle.onLowMemory()

        override fun onConfigurationChanged(newConfig: Configuration) =
            DistributedAppLifecycle.onConfigurationChanged(
                newConfig.orientation,
                newConfig.screenWidthDp,
                newConfig.screenHeightDp,
                newConfig.densityDpi,
                newConfig.uiMode,
                newConfig.locales.toLanguageTags(),
            )
    }

    @JvmStatic private external fun onCreate()

    @JvmStatic private external fun onTrimMemory(level: Int)

    @JvmStatic private external fun onLowMemory()

    @JvmStatic private external fun onConfigurationChanged(
        orientation: Int,
        screenWidthDp: Int,
        screenHeightDp: Int,
        densityDpi: Int,
        uiMode: Int,
        locales: String,
    )

    @JvmStatic private external fun onActivityCreated(id: Long, className: String, savedInstanceState: Bundle?)

    @JvmStatic private external fun onActivityStarted(id: Long, className: String)

    @JvmStatic private external fun onActivityResumed(id: Long, className: String)

    @JvmStatic private external fun onActivityPaused(id: Long, className: String)

    @JvmStatic private external fun onActivityStopped(id: Long, className: String)

    @JvmStatic private external fun onActivitySaveInstanceState(id: Long, className: String, outState: Bundle)

    @JvmStatic private external fun onActivityDestroyed(id: Long, className: String)
}
