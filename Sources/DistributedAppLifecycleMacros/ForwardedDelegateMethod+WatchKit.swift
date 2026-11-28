extension ForwardedDelegateMethod {
    /// Every method the macro forwards for WatchKit's `WKApplicationDelegate`.
    static let watchKit: [Self] = [
        .watchKitNotice("applicationDidFinishLaunching"),
        .watchKitNotice("applicationDidBecomeActive"),
        .watchKitNotice("applicationWillResignActive"),
        .watchKitNotice("applicationDidEnterBackground"),
        .watchKitNotice("applicationWillEnterForeground"),
        // Overloaded: WKApplicationDelegate's handle(_:) also takes a workout configuration, a user
        // activity or an extended runtime session, none of which is forwarded. Told apart by the
        // parameter's type as written: the plugin sees syntax alone, so a typealias for the set
        // isn't recognised, and the macro adds this one beside it (documented on the macro). The
        // listeners' forwarding completes the tasks that end with the call once they have all
        // returned, so it returns nothing.
        Self(
            baseName: "handle",
            parameters: [Parameter(label: "_", name: "backgroundTasks", type: "Set<WatchKit.WKRefreshBackgroundTask>")],
            reply: .nothing,
            isOverloaded: true
        ),
    ]

    /// A notice, `<baseName>()`, which takes nothing and doesn't answer.
    fileprivate static func watchKitNotice(_ baseName: String) -> Self {
        Self(baseName: baseName, parameters: [], reply: .nothing)
    }
}
