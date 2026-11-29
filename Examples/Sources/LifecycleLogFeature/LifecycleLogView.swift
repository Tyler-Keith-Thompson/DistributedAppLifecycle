#if canImport(SwiftUI) && (canImport(UIKit) || canImport(AppKit))
import DistributedAppLifecycle
import SwiftUI

/// The screen every example app shows: the lifecycle events this module's listeners received,
/// oldest first, as they arrive.
public struct LifecycleLogView: View {
    private let log: LifecycleLog?

    /// A screen showing the log of this module's application delegate listener.
    public init() {
        log = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates.lifecycleLog
    }

    public var body: some View {
        NavigationStack {
            Group {
                if let log {
                    List(log.events) { event in
                        LabeledContent(event.method, value: event.listener.title)
                    }
                } else {
                    ContentUnavailableView(
                        "No listener",
                        systemImage: "questionmark.circle",
                        description: Text("ApplicationLifecycleListener's record isn't linked into the app.")
                    )
                }
            }
            .navigationTitle("Lifecycle events")
        }
    }
}

extension LifecycleEvent.Listener {
    fileprivate var title: String {
        switch self {
        case .application: "App"
        case .scene: "Scene"
        }
    }
}
#endif
