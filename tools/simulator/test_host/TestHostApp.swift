import SwiftUI

/// The app the tvOS and visionOS simulator tests run inside. UIKit needs a running application to
/// give windows a scene; this one shows nothing of its own.
// A copy of tools/test_host's, which is the project template's (its `--simulator` piece), so that
// one stays as the template ships it.
@main
struct TestHostApp: App {
    var body: some Scene {
        WindowGroup {
            EmptyView()
        }
    }
}
