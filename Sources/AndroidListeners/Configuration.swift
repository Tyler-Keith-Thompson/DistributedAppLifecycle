/// The device configuration Android passes to `onConfigurationChanged`: the parts of
/// `android.content.res.Configuration` that tell a listener what changed.
///
/// The fields keep Android's names and values, so its documentation and constants apply as they
/// are (`ORIENTATION_PORTRAIT` is 1, `UI_MODE_NIGHT_YES` is `0x20` in ``uiMode``).
public struct Configuration: Hashable, Sendable {
    /// `orientation`: `ORIENTATION_UNDEFINED` (0), `ORIENTATION_PORTRAIT` (1) or
    /// `ORIENTATION_LANDSCAPE` (2).
    public var orientation: Int32
    /// `screenWidthDp`: the available screen width, in density-independent pixels.
    public var screenWidthDp: Int32
    /// `screenHeightDp`: the available screen height, in density-independent pixels.
    public var screenHeightDp: Int32
    /// `densityDpi`: the screen's density, in dots per inch.
    public var densityDpi: Int32
    /// `uiMode`: the user interface mode's type and night bits (`UI_MODE_TYPE_MASK`,
    /// `UI_MODE_NIGHT_MASK`).
    public var uiMode: Int32
    /// `getLocales()`: the user's locales as BCP 47 language tags, most preferred first.
    public var locales: [String]

    /// A configuration of these values.
    ///
    /// - Parameters:
    ///   - orientation: `orientation`, one of the `ORIENTATION_` constants.
    ///   - screenWidthDp: `screenWidthDp`.
    ///   - screenHeightDp: `screenHeightDp`.
    ///   - densityDpi: `densityDpi`.
    ///   - uiMode: `uiMode`.
    ///   - locales: The language tags of `getLocales()`, most preferred first.
    public init(orientation: Int32, screenWidthDp: Int32, screenHeightDp: Int32, densityDpi: Int32, uiMode: Int32, locales: [String]) {
        self.orientation = orientation
        self.screenWidthDp = screenWidthDp
        self.screenHeightDp = screenHeightDp
        self.densityDpi = densityDpi
        self.uiMode = uiMode
        self.locales = locales
    }
}
