extension ForwardedDelegateMethod {
    /// Every method the macro forwards for AppKit's `NSApplicationDelegate`.
    static let appKit: [Self] = [
        .appKitNotice("applicationWillFinishLaunching"),
        .appKitNotice("applicationDidFinishLaunching"),
        .appKitNotice("applicationWillBecomeActive"),
        .appKitNotice("applicationDidBecomeActive"),
        .appKitNotice("applicationWillResignActive"),
        .appKitNotice("applicationDidResignActive"),
        .appKitNotice("applicationWillHide"),
        .appKitNotice("applicationDidHide"),
        .appKitNotice("applicationWillUnhide"),
        .appKitNotice("applicationDidUnhide"),
        .appKitNotice("applicationWillTerminate"),
        // The delegate itself too, so the listeners' forwarding can wait for its reply when it
        // answers later.
        Self(
            baseName: "applicationShouldTerminate",
            parameters: [Parameter(label: "_", name: "sender", type: "AppKit.NSApplication")],
            reply: .answer(.shouldTerminate),
            passesDelegate: true
        ),
        // Never added: a delegate that implements it opens files and URLs through it rather than
        // through NSDocumentController, so its mere presence would change the app's behavior.
        Self(
            baseName: "application",
            parameters: [
                Parameter(label: "_", name: "application", type: "AppKit.NSApplication"),
                Parameter(label: "open", name: "urls", type: "[Foundation.URL]"),
            ],
            reply: .nothing,
            isAddedWhenMissing: false
        ),
    ]

    /// A notice, `<baseName>(_:)`, which takes the notification AppKit posts and doesn't answer.
    fileprivate static func appKitNotice(_ baseName: String) -> Self {
        Self(baseName: baseName, parameters: [Parameter(label: "_", name: "notification", type: "Foundation.Notification")], reply: .nothing)
    }
}
