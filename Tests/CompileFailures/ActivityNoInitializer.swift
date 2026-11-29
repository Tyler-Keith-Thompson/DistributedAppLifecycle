import AndroidListeners

@DistributedActivityDelegate
final class ScreenTimer {
    let name: String

    init(name: String) {
        self.name = name
    }
}
