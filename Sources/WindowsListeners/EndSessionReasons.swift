/// Why a Windows session is ending, as `WM_QUERYENDSESSION` and `WM_ENDSESSION` say in their
/// `lParam`.
///
/// Empty means the system is shutting down or restarting. Each option's raw value is its
/// `ENDSESSION_` flag's.
public struct EndSessionReasons: OptionSet, Hashable, Sendable {
    public let rawValue: UInt32

    /// The reasons whose `ENDSESSION_` flags are set in `rawValue`.
    ///
    /// - Parameter rawValue: The flags, as the messages' `lParam` holds them.
    public init(rawValue: UInt32) {
        self.rawValue = rawValue
    }

    /// `ENDSESSION_CLOSEAPP`: the app uses a file that must be replaced, the system is being
    /// serviced, or its resources are exhausted.
    public static let closeApplication = Self(rawValue: 0x0000_0001)

    /// `ENDSESSION_CRITICAL`: the session ends whatever the listeners answer.
    public static let critical = Self(rawValue: 0x4000_0000)

    /// `ENDSESSION_LOGOFF`: the user is logging off.
    public static let logoff = Self(rawValue: 0x8000_0000)
}
