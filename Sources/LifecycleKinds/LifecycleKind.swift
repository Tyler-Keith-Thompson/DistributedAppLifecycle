// The kinds as numbers, in a module that depends on nothing, so the macro plugin (built for the
// host) and the library (built for the target) both import the same constants. A mismatch between
// what the plugin writes and what the library reads would show only at run time, as a set with no
// listeners in it.

/// The LinkerSets kind of each delegate family's listener records.
///
/// A kind is four ASCII letters read as a big-endian 32-bit integer, one byte per letter, so it
/// stays readable in a hex dump of the records.
public enum LifecycleKind {
    /// The kind of application delegate listeners, `"dapd"`.
    public static let appDelegate: UInt32 = 0x6461_7064
    /// The kind of macOS application delegate listeners, `"dmad"`.
    public static let macAppDelegate: UInt32 = 0x646D_6164
    /// The kind of scene delegate listeners, `"dscn"`.
    public static let sceneDelegate: UInt32 = 0x6473_636E
    /// The kind of watchOS application delegate listeners, `"dwkd"`.
    public static let watchAppDelegate: UInt32 = 0x6477_6B64
    /// The kind of process listeners, `"dprc"`.
    public static let processDelegate: UInt32 = 0x6470_7263
    /// The kind of Android activity listeners, `"dact"`.
    public static let activityDelegate: UInt32 = 0x6461_6374
    /// The kind of Android application listeners, `"dana"`.
    public static let androidApplicationDelegate: UInt32 = 0x6461_6E61
    /// The kind of Windows session listeners, `"dses"`.
    public static let windowsSessionDelegate: UInt32 = 0x6473_6573
}
