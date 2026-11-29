import WindowsListeners

@DistributedWindowsSessionDelegate
struct DraftSaver {
    let folder: String

    init(folder: String) {
        self.folder = folder
    }
}
