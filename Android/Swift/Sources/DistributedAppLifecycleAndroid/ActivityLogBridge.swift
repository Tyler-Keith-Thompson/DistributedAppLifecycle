import ActivityLogFeature
import jni

/// `ActivityLog.entries()` in the Android app (`com.example.distributedapplifecycle.ActivityLog`):
/// every line the feature module's listeners logged, oldest first, one per line.
///
/// - Parameter environment: The calling thread's JNI environment.
/// - Returns: The lines, joined with newlines, or `nil` with OutOfMemoryError thrown into Java.
@_cdecl("Java_com_example_distributedapplifecycle_ActivityLog_entries")
public func entries(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass) -> jstring? {
    // Called on the main thread, as every lifecycle callback is.
    let text = MainActor.assumeIsolated { ActivityLog.shared.entries.joined(separator: "\n") }
    // The VM fills every attached thread's function table; a missing entry is a broken VM that no
    // caller could recover from, so the force unwraps trap. The lines are ASCII, which modified
    // UTF-8 encodes as UTF-8 does.
    return environment.pointee!.pointee.NewStringUTF!(environment, text)
}
