/// Makes a type one of the program's Windows session listeners.
///
/// One listener of the type is created with `init()` when the app's window procedure forwards its
/// first session message, and kept for the rest of the process's life. It hears the session end
/// through the ``DistributedWindowsSessionDelegate`` methods it implements:
///
/// ```swift
/// @DistributedWindowsSessionDelegate
/// struct DraftSaver {
///     func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
///         if ending { Drafts.shared.save() }
///     }
/// }
/// ```
///
/// The macro conforms the type to ``DistributedWindowsSessionDelegate`` and writes a LinkerSets
/// record of kind `LifecycleKind.windowsSessionDelegate` holding its type. Nothing else registers
/// it.
///
/// It is a compile-time error to apply it to anything but a struct or a final class, to one that
/// declares initializers but no `init()` (a failable, throwing or async one doesn't count), to a
/// generic type, or to one declared inside a function, in a generic type's body, or in an
/// extension of one that names generic arguments (`extension Feature<Int>`) or has a `where`
/// clause. The macro reports each of these with its own error. A type declared in a plain
/// `extension Feature` of a generic type fails too, but inside the expansion, since that
/// extension's syntax doesn't say its type is generic.
@attached(peer)
@attached(extension, conformances: DistributedWindowsSessionDelegate)
public macro DistributedWindowsSessionDelegate() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributedWindowsSessionDelegateMacro")
