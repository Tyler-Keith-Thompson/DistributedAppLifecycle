package com.example.distributedapplifecycle

import android.app.Application
import android.content.ComponentCallbacks2
import androidx.lifecycle.Lifecycle
import androidx.test.core.app.ActivityScenario
import androidx.test.core.app.ApplicationProvider
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import io.github.tylerkeiththompson.distributedapplifecycle.DistributedAppLifecycle
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertThrows
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith

// Instrumented tests, on an emulator or a device (`just android-test`). The listeners are the
// feature module's (Android/Swift/Sources/ActivityLogFeature), which nothing registers: the
// Kotlin shim forwards each callback through JNI, and AndroidListeners finds them through their
// LinkerSets records. Each test reads the lines the log gained while it ran, since the log keeps
// every test's lines and the app's launch.
@RunWith(AndroidJUnit4::class)
class ActivityLifecycleTest {
    @Test
    fun aFeatureModulesListenerHearsEachCallbackOfItsActivityBetweenItsCreationAndRelease() {
        val instrumentation = InstrumentationRegistry.getInstrumentation()
        var before = 0
        instrumentation.runOnMainSync { before = ActivityLog.entries().lines().filter { it.isNotEmpty() }.size }

        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            scenario.moveToState(Lifecycle.State.CREATED)
        }

        var entries = listOf<String>()
        instrumentation.runOnMainSync { entries = ActivityLog.entries().lines().filter { it.isNotEmpty() }.drop(before) }
        val listener = entries.first { it.endsWith(" init") }.split(" ")[1]
        val activity = entries.first { it.startsWith("listener $listener onActivityCreated ") }.split(" ")[3]
        val expected = listOf(
            "listener $listener init",
            "listener $listener onActivityCreated $activity restored=none",
            "listener $listener onActivityStarted $activity",
            "listener $listener onActivityResumed $activity",
            "listener $listener onActivityPaused $activity",
            "listener $listener onActivityStopped $activity",
            "listener $listener onActivitySaveInstanceState $activity",
            "listener $listener onActivityDestroyed $activity",
            "listener $listener deinit",
        )
        val actual = entries.filter { it.startsWith("listener $listener ") }
        assertEquals(expected, actual)
    }

    @Test
    fun aRecreatedActivityGetsANewListenerThatGetsBackWhatTheOldOneSaved() {
        val instrumentation = InstrumentationRegistry.getInstrumentation()
        var before = 0
        instrumentation.runOnMainSync { before = ActivityLog.entries().lines().filter { it.isNotEmpty() }.size }

        ActivityScenario.launch(MainActivity::class.java).use { scenario ->
            scenario.recreate()
        }

        var entries = listOf<String>()
        instrumentation.runOnMainSync { entries = ActivityLog.entries().lines().filter { it.isNotEmpty() }.drop(before) }
        val listeners = entries.filter { it.endsWith(" init") }.map { it.split(" ")[1] }
        val (old, new) = listeners.take(2)
        val oldActivity = entries.first { it.startsWith("listener $old onActivityCreated ") }.split(" ")[3]
        val newActivity = entries.first { it.startsWith("listener $new onActivityCreated ") }.split(" ")[3]
        val expectedOldEnd = listOf(
            "listener $old onActivitySaveInstanceState $oldActivity",
            "listener $old onActivityDestroyed $oldActivity",
            "listener $old deinit",
        )
        val expectedNewCreated = "listener $new onActivityCreated $newActivity restored=$oldActivity"
        val actualOld = entries.filter { it.startsWith("listener $old ") }
        assertNotEquals(old, new)
        assertNotEquals(oldActivity, newActivity)
        assertEquals(expectedOldEnd, actualOld.takeLast(3))
        assertTrue(entries.indexOf("listener $old deinit") < entries.indexOf("listener $new init"))
        assertEquals(expectedNewCreated, entries.first { it.startsWith("listener $new onActivityCreated ") })
    }

    @Suppress("DEPRECATION") // Application.onLowMemory: Android still sends it.
    @Test
    fun anApplicationListenerHearsCreationTrimsLowMemoryAndConfigurationChanges() {
        val instrumentation = InstrumentationRegistry.getInstrumentation()
        val application = ApplicationProvider.getApplicationContext<Application>()
        var before = 0
        instrumentation.runOnMainSync { before = ActivityLog.entries().lines().filter { it.isNotEmpty() }.size }
        val orientation = application.resources.configuration.orientation
        val expected = listOf(
            "application onTrimMemory ${ComponentCallbacks2.TRIM_MEMORY_UI_HIDDEN}",
            "application onLowMemory",
            "application onConfigurationChanged orientation=$orientation",
        )

        instrumentation.runOnMainSync {
            application.onTrimMemory(ComponentCallbacks2.TRIM_MEMORY_UI_HIDDEN)
            application.onLowMemory()
            application.onConfigurationChanged(application.resources.configuration)
        }

        var all = listOf<String>()
        instrumentation.runOnMainSync { all = ActivityLog.entries().lines().filter { it.isNotEmpty() } }
        val actual = all.drop(before).filter { it.startsWith("application ") }
        assertEquals(expected, actual)
        assertEquals("application onCreate", all.first { it.startsWith("application ") })
    }

    @Test
    fun installingOffTheMainThreadThrowsIllegalStateException() {
        val application = ApplicationProvider.getApplicationContext<Application>()

        // The instrumentation runs tests on a thread of its own, not the main thread.
        assertThrows(IllegalStateException::class.java) { DistributedAppLifecycle.install(application) }
    }
}
