package com.example.distributedapplifecycle

import android.app.Application
import io.github.tylerkeiththompson.distributedapplifecycle.DistributedAppLifecycle

/** The app: loads its Swift half and forwards the lifecycle to the Swift listeners. */
class ExampleApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        System.loadLibrary("DistributedAppLifecycleAndroid")
        DistributedAppLifecycle.install(this)
    }
}
