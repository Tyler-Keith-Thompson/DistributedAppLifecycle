package com.example.distributedapplifecycle

/** What the feature module's Swift listeners heard, from the app's Swift half through JNI. */
object ActivityLog {
    /** Every line the listeners logged, oldest first, one per line. Call it on the main thread. */
    @JvmStatic
    external fun entries(): String
}
