import LifecycleKinds

#if canImport(SwiftUI)
import SwiftUI

/// The screen every example app shows: the kind its app delegate listeners are recorded under.
public struct ExampleView: View {
    /// A screen showing the app delegate listeners' kind.
    public init() {}

    public var body: some View {
        Text("App delegate listeners: \(LifecycleKind.letters(of: LifecycleKind.appDelegate))")
            .font(.title)
            .padding()
    }
}
#endif

extension LifecycleKind {
    /// The four ASCII letters `kind` is read from, most significant byte first.
    ///
    /// - Parameter kind: A kind, such as `LifecycleKind.appDelegate`.
    /// - Returns: The kind's bytes as text, such as `"dapd"`.
    public static func letters(of kind: UInt32) -> String {
        String(decoding: [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: kind >> $0) }, as: UTF8.self)
    }
}
