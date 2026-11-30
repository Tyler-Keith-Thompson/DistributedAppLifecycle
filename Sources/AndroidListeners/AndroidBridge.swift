// The JNI functions the Kotlin shim calls (`DistributedAppLifecycle` in the Java package
// `io.github.tylerkeiththompson.distributedapplifecycle`), one per Android callback. Each turns
// the Java arguments into Swift values and forwards to the listeners. Their names are JNI's for the
// shim's methods; the Swift names start with an underscore, as no Swift code calls them.
//
// Plain JNI through the NDK's jni.h, which the Swift SDK for Android exports as the module `jni`,
// rather than swift-java: the bridge is a dozen calls with primitive and String arguments and a
// Bundle, which doesn't need swift-java's generated wrappers or its dependency on Java at build time.

#if os(Android)
import jni

// The listeners the bridge forwards to. Globals, because Java calls the bridge through C functions
// with no Swift instance to hold them. Isolated to the main actor rather than behind a Mutex:
// Android calls every lifecycle callback on the main thread, where Swift's main actor runs too, and
// the listeners are main-actor types that aren't Sendable.
@MainActor private var activities = ActivityListeners()
@MainActor private var applications = ApplicationListeners()

// Before each application event, the bridge follows the loads since the last one, so a listener
// module loaded with dlopen hears the events after it. Before each activity event it follows them
// too, so a listener whose module was unloaded hears none; a module loaded since gives listeners
// only to the activities created after it, as their creation follows the loads.
//
// Each forwarding call reads a copy of the global rather than calling through it: a listener whose
// call led to another callback would otherwise overlap a mutation of the global with the read, and
// trap.
//
// Every function reaches the listeners through MainActor.assumeIsolated, which traps off the main
// thread. It can't fire: the shim's external functions are private, so only the shim calls these,
// and it calls them only from Application.ActivityLifecycleCallbacks and ComponentCallbacks2, which
// Android delivers on the application's main thread, and from install(), which throws
// IllegalStateException on any other thread before calling one. That thread is the process's first,
// which the Swift runtime takes as the main actor's. A trap beats a thrown error: Android's callbacks
// return nothing, so no caller could handle one, and running the main-actor listeners on another
// thread would race with those the main thread runs.

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onCreate")
public func _bridgeOnCreate(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass) {
    MainActor.assumeIsolated {
        applications.create()
        let current = applications
        current.onCreate()
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onTrimMemory")
public func _bridgeOnTrimMemory(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass, _ level: jint) {
    MainActor.assumeIsolated {
        applications.followLoads()
        let current = applications
        current.onTrimMemory(TrimMemoryLevel(rawValue: level))
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onLowMemory")
public func _bridgeOnLowMemory(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass) {
    MainActor.assumeIsolated {
        applications.followLoads()
        let current = applications
        current.onLowMemory()
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onConfigurationChanged")
public func _bridgeOnConfigurationChanged(
    _ environment: UnsafeMutablePointer<JNIEnv?>,
    _: jclass,
    _ orientation: jint,
    _ screenWidthDp: jint,
    _ screenHeightDp: jint,
    _ densityDpi: jint,
    _ uiMode: jint,
    _ locales: jstring
) {
    environment.stoppingAtJavaException { () throws(JavaException) in
        // LocaleList.toLanguageTags(): the tags, comma-separated, or empty for none.
        let tags = try environment.string(locales).split(separator: ",").map(String.init)
        let configuration = Configuration(
            orientation: orientation,
            screenWidthDp: screenWidthDp,
            screenHeightDp: screenHeightDp,
            densityDpi: densityDpi,
            uiMode: uiMode,
            locales: tags
        )
        MainActor.assumeIsolated {
            applications.followLoads()
            let current = applications
            current.onConfigurationChanged(configuration)
        }
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onActivityCreated")
public func _bridgeOnActivityCreated(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass, _ id: jlong, _ className: jstring, _ savedInstanceState: jobject?) {
    environment.stoppingAtJavaException { () throws(JavaException) in
        let activity = try environment.activity(id, className)
        let saved: InstanceState? = if let savedInstanceState { try environment.instanceState(from: savedInstanceState) } else { nil }
        MainActor.assumeIsolated {
            activities.create(for: activity)
            let current = activities
            current.onActivityCreated(activity, savedInstanceState: saved)
        }
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onActivityStarted")
public func _bridgeOnActivityStarted(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass, _ id: jlong, _ className: jstring) {
    environment.stoppingAtJavaException { () throws(JavaException) in
        let activity = try environment.activity(id, className)
        MainActor.assumeIsolated {
            activities.followLoads()
            let current = activities
            current.onActivityStarted(activity)
        }
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onActivityResumed")
public func _bridgeOnActivityResumed(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass, _ id: jlong, _ className: jstring) {
    environment.stoppingAtJavaException { () throws(JavaException) in
        let activity = try environment.activity(id, className)
        MainActor.assumeIsolated {
            activities.followLoads()
            let current = activities
            current.onActivityResumed(activity)
        }
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onActivityPaused")
public func _bridgeOnActivityPaused(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass, _ id: jlong, _ className: jstring) {
    environment.stoppingAtJavaException { () throws(JavaException) in
        let activity = try environment.activity(id, className)
        MainActor.assumeIsolated {
            activities.followLoads()
            let current = activities
            current.onActivityPaused(activity)
        }
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onActivityStopped")
public func _bridgeOnActivityStopped(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass, _ id: jlong, _ className: jstring) {
    environment.stoppingAtJavaException { () throws(JavaException) in
        let activity = try environment.activity(id, className)
        MainActor.assumeIsolated {
            activities.followLoads()
            let current = activities
            current.onActivityStopped(activity)
        }
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onActivitySaveInstanceState")
public func _bridgeOnActivitySaveInstanceState(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass, _ id: jlong, _ className: jstring, _ outState: jobject) {
    environment.stoppingAtJavaException { () throws(JavaException) in
        let activity = try environment.activity(id, className)
        let saved = MainActor.assumeIsolated {
            activities.followLoads()
            let current = activities
            return current.onActivitySaveInstanceState(activity)
        }
        try environment.write(saved, to: outState)
    }
}

@_cdecl("Java_io_github_tylerkeiththompson_distributedapplifecycle_DistributedAppLifecycle_onActivityDestroyed")
public func _bridgeOnActivityDestroyed(_ environment: UnsafeMutablePointer<JNIEnv?>, _: jclass, _ id: jlong, _ className: jstring) {
    environment.stoppingAtJavaException { () throws(JavaException) in
        let activity = try environment.activity(id, className)
        MainActor.assumeIsolated {
            activities.followLoads()
            let current = activities
            current.onActivityDestroyed(activity)
            activities.release(for: activity)
        }
    }
}

/// A JNI call failed, so the bridge stops: the Java exception it threw stays pending, and Java
/// throws it from the shim's call once the native method returns.
///
/// After a call that can throw, the bridge checks for an exception before its next JNI call, as
/// JNI requires; with one pending it makes none but those JNI allows then (releasing strings and
/// local references).
private struct JavaException: Error {}

// The VM fills every attached thread's function table, and every entry the bridge calls; a missing
// one is a broken VM that no caller could recover from, so the force unwraps of `pointee` and of
// the table's entries trap rather than throw.
extension UnsafeMutablePointer<JNIEnv?> {
    /// The JNI function table.
    fileprivate var functions: JNINativeInterface {
        pointee!.pointee
    }

    /// Runs `body`, which stops at the first JNI call that throws, leaving its exception pending.
    fileprivate func stoppingAtJavaException(_ body: () throws(JavaException) -> Void) {
        do {
            try body()
        } catch {
            // Nothing to do: Java sees the pending exception when the native method returns.
        }
    }

    /// The result of `call`, a JNI call that can throw a Java exception.
    ///
    /// - Throws: ``JavaException`` when it threw one, which stays pending.
    fileprivate func checked<Result>(_ call: (JNINativeInterface) -> Result) throws(JavaException) -> Result {
        let functions = functions
        let result = call(functions)
        guard functions.ExceptionCheck!(self) == JNI_FALSE else { throw JavaException() }
        return result
    }

    /// The activity of `id` and the class named by the Java string `className`.
    ///
    /// - Throws: ``JavaException`` when the VM couldn't hand over the name's characters.
    fileprivate func activity(_ id: jlong, _ className: jstring) throws(JavaException) -> Activity {
        Activity(id: id, className: try string(className))
    }

    /// A Java string's characters.
    ///
    /// - Throws: ``JavaException`` when the VM couldn't hand them over (it has thrown
    ///   OutOfMemoryError).
    // Through UTF-16 rather than GetStringUTFChars, whose modified UTF-8 encodes a character
    // outside the Basic Multilingual Plane as two surrogates, which Swift would replace.
    fileprivate func string(_ value: jstring) throws(JavaException) -> String {
        let functions = functions
        // GetStringLength throws nothing.
        let length = Int(functions.GetStringLength!(self, value))
        // GetStringChars gives nil only once it has thrown OutOfMemoryError.
        guard let characters = try checked({ $0.GetStringChars!(self, value, nil) }) else { throw JavaException() }
        defer { functions.ReleaseStringChars!(self, value, characters) }
        return String(decoding: UnsafeBufferPointer(start: characters, count: length), as: UTF16.self)
    }

    /// A new local reference to a Java string of `value`'s characters, which the caller deletes.
    ///
    /// - Throws: ``JavaException`` when the VM is out of memory.
    fileprivate func javaString(_ value: String) throws(JavaException) -> jstring {
        // A terminator, so the buffer is never empty and its address never nil; the length leaves it
        // out.
        let units = Array(value.utf16) + [0]
        let string = try checked { functions in
            units.withUnsafeBufferPointer { functions.NewString!(self, $0.baseAddress, jsize(units.count - 1)) }
        }
        // NewString gives nil only once it has thrown OutOfMemoryError.
        guard let string else { throw JavaException() }
        return string
    }

    /// The listeners' keys in `bundle`: those starting with
    /// ``ActivityListeners/bundleKeyPrefix`` whose value is a string, a long, a double or a
    /// Boolean. A key of another kind of value is left out.
    ///
    /// - Throws: ``JavaException`` when a call into the Bundle threw.
    fileprivate func instanceState(from bundle: jobject) throws(JavaException) -> InstanceState {
        var state = InstanceState()
        let functions = functions
        // GetObjectClass throws nothing, and gives a non-null object's class.
        guard let bundleClass = functions.GetObjectClass!(self, bundle) else { return state }
        defer { functions.DeleteLocalRef!(self, bundleClass) }
        guard let keySet = try checked({ $0.GetMethodID!(self, bundleClass, "keySet", "()Ljava/util/Set;") }),
              let get = try checked({ $0.GetMethodID!(self, bundleClass, "get", "(Ljava/lang/String;)Ljava/lang/Object;") }),
              let keys = try checked({ $0.CallObjectMethodA!(self, bundle, keySet, nil) })
        else { return state }
        defer { functions.DeleteLocalRef!(self, keys) }
        guard let keysClass = functions.GetObjectClass!(self, keys) else { return state }
        defer { functions.DeleteLocalRef!(self, keysClass) }
        guard let toArray = try checked({ $0.GetMethodID!(self, keysClass, "toArray", "()[Ljava/lang/Object;") }),
              let array = try checked({ $0.CallObjectMethodA!(self, keys, toArray, nil) })
        else { return state }
        defer { functions.DeleteLocalRef!(self, array) }
        let boxes = try Boxes(self)
        defer { boxes.release() }
        // GetArrayLength throws nothing.
        for index in 0..<functions.GetArrayLength!(self, array) {
            // Each key and value is deleted before the next iteration, so a Bundle of any size holds
            // at most two of them at a time, beside the eight references above and the method's
            // arguments: within the 16 local references JNI guarantees a native method.
            guard let key = try checked({ $0.GetObjectArrayElement!(self, array, index) }) else { continue }
            defer { functions.DeleteLocalRef!(self, key) }
            let name = try string(key)
            guard name.hasPrefix(ActivityListeners.bundleKeyPrefix) else { continue }
            var argument = jvalue(l: key)
            // A key whose value is null gives nil without throwing.
            guard let value = try checked({ $0.CallObjectMethodA!(self, bundle, get, &argument) }) else { continue }
            defer { functions.DeleteLocalRef!(self, value) }
            state[name] = try boxes.value(of: value)
        }
        return state
    }

    /// Writes each of `state`'s keys into `bundle` with the `put` method of its value's kind.
    ///
    /// - Throws: ``JavaException`` when a call into the Bundle threw, leaving the keys before it
    ///   written.
    fileprivate func write(_ state: InstanceState, to bundle: jobject) throws(JavaException) {
        let functions = functions
        // GetObjectClass throws nothing, and gives a non-null object's class.
        guard let bundleClass = functions.GetObjectClass!(self, bundle) else { return }
        defer { functions.DeleteLocalRef!(self, bundleClass) }
        guard let putString = try checked({ $0.GetMethodID!(self, bundleClass, "putString", "(Ljava/lang/String;Ljava/lang/String;)V") }),
              let putLong = try checked({ $0.GetMethodID!(self, bundleClass, "putLong", "(Ljava/lang/String;J)V") }),
              let putDouble = try checked({ $0.GetMethodID!(self, bundleClass, "putDouble", "(Ljava/lang/String;D)V") }),
              let putBoolean = try checked({ $0.GetMethodID!(self, bundleClass, "putBoolean", "(Ljava/lang/String;Z)V") })
        else { return }
        for key in state.keys {
            guard let value = state[key] else { continue }
            // Deleted before the next key, as is a string value: at most two at a time.
            let javaKey = try javaString(key)
            defer { functions.DeleteLocalRef!(self, javaKey) }
            switch value {
            case .string(let string):
                let javaValue = try javaString(string)
                defer { functions.DeleteLocalRef!(self, javaValue) }
                var arguments = [jvalue(l: javaKey), jvalue(l: javaValue)]
                try checked { $0.CallVoidMethodA!(self, bundle, putString, &arguments) }
            case .long(let long):
                var arguments = [jvalue(l: javaKey), jvalue(j: long)]
                try checked { $0.CallVoidMethodA!(self, bundle, putLong, &arguments) }
            case .double(let double):
                var arguments = [jvalue(l: javaKey), jvalue(d: double)]
                try checked { $0.CallVoidMethodA!(self, bundle, putDouble, &arguments) }
            case .boolean(let boolean):
                var arguments = [jvalue(l: javaKey), jvalue(z: boolean ? jboolean(JNI_TRUE) : jboolean(JNI_FALSE))]
                try checked { $0.CallVoidMethodA!(self, bundle, putBoolean, &arguments) }
            }
        }
    }
}

/// The boxed Java types a saved value can be, and how to unbox each, looked up once per read of a
/// Bundle.
private struct Boxes {
    let environment: UnsafeMutablePointer<JNIEnv?>
    let string: jclass?
    let long: jclass?
    let double: jclass?
    let boolean: jclass?
    let longValue: jmethodID?
    let doubleValue: jmethodID?
    let booleanValue: jmethodID?

    /// The boxed types, looked up through `environment`.
    ///
    /// - Throws: ``JavaException`` when a lookup threw. The classes found before it are local
    ///   references the native method's return deletes.
    init(_ environment: UnsafeMutablePointer<JNIEnv?>) throws(JavaException) {
        self.environment = environment
        string = try environment.checked { $0.FindClass!(environment, "java/lang/String") }
        long = try environment.checked { $0.FindClass!(environment, "java/lang/Long") }
        double = try environment.checked { $0.FindClass!(environment, "java/lang/Double") }
        boolean = try environment.checked { $0.FindClass!(environment, "java/lang/Boolean") }
        longValue = if let long { try environment.checked { $0.GetMethodID!(environment, long, "longValue", "()J") } } else { nil }
        doubleValue = if let double { try environment.checked { $0.GetMethodID!(environment, double, "doubleValue", "()D") } } else { nil }
        booleanValue = if let boolean { try environment.checked { $0.GetMethodID!(environment, boolean, "booleanValue", "()Z") } } else { nil }
    }

    /// Deletes the classes' local references.
    func release() {
        let functions = environment.functions
        for reference in [string, long, double, boolean] {
            if let reference { functions.DeleteLocalRef!(environment, reference) }
        }
    }

    /// The saved value a boxed Java object holds, or `nil` when it is none of the four kinds.
    ///
    /// - Throws: ``JavaException`` when unboxing it threw.
    func value(of object: jobject) throws(JavaException) -> InstanceState.Value? {
        let functions = environment.functions
        // IsInstanceOf throws nothing.
        if let string, functions.IsInstanceOf!(environment, object, string) == JNI_TRUE {
            return .string(try environment.string(object))
        }
        if let long, let longValue, functions.IsInstanceOf!(environment, object, long) == JNI_TRUE {
            return .long(try environment.checked { $0.CallLongMethodA!(environment, object, longValue, nil) })
        }
        if let double, let doubleValue, functions.IsInstanceOf!(environment, object, double) == JNI_TRUE {
            return .double(try environment.checked { $0.CallDoubleMethodA!(environment, object, doubleValue, nil) })
        }
        if let boolean, let booleanValue, functions.IsInstanceOf!(environment, object, boolean) == JNI_TRUE {
            return .boolean(try environment.checked { $0.CallBooleanMethodA!(environment, object, booleanValue, nil) } == JNI_TRUE)
        }
        return nil
    }
}
#endif
