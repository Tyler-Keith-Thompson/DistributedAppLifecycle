# Listening to a Windows session

Hear a Windows session end, when the user logs off or the system shuts down, from any module of an
app with windows.

## Overview

Windows asks every top-level window whether the session may end with `WM_QUERYENDSESSION`, then
tells it the outcome with `WM_ENDSESSION`. Those messages reach a window procedure, which has no
delegate object to mark. So the app's window procedure makes one call with each message,
`SessionListeners.windowProcedure(_:_:_:)`, and that call forwards the two session messages to
every session listener in the program, found through LinkerSets. The call exists on Windows alone;
the listeners build everywhere.

Session listeners live in their own module, `WindowsListeners`, which `import
DistributedAppLifecycle` leaves out. Add its product to the app and to each module that listens:

```swift
.target(name: "Drafts", dependencies: [
    .product(name: "WindowsListeners", package: "DistributedAppLifecycle"),
]),
```

### Write a listener

Mark a struct or a final class with `@DistributedWindowsSessionDelegate`, and implement the methods
it needs. They take the messages' names, and each has a default:

```swift
import WindowsListeners

@DistributedWindowsSessionDelegate
struct DraftSaver {
    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        // Ask to keep the session while a draft is unsaved, unless it ends whatever the answer.
        reasons.contains(.critical) || Drafts.shared.isSaved
    }

    func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
        if ending { Drafts.shared.save() }
    }
}
```

``/WindowsListeners/DistributedWindowsSessionDelegate`` is isolated to the main actor, as a window
procedure runs on the thread that made its window. One listener of each marked type is created with
`init()` on the first session message, and kept for the rest of the process's life.

### Forward the messages

Call the forwarding function from the window procedure of the app's main top-level window with
every message, and return its result when there is one:

```swift
import WindowsListeners
import WinSDK

func mainWindowProcedure(_ window: HWND?, _ message: UINT, _ wParam: WPARAM, _ lParam: LPARAM) -> LRESULT {
    // The window was created on the main thread, whose messages this procedure handles.
    if let result = MainActor.assumeIsolated({ SessionListeners.windowProcedure(message, wParam, lParam) }) {
        return result
    }
    return DefWindowProcW(window, message, wParam, lParam)
}
```

It returns `nil` for every other message, which the window procedure handles as before. Forward
from one window only: Windows sends the messages to every top-level window, so from two, each
listener would hear each message twice.

A WinUI app built with swift-winrt has no window procedure of its own, but its window has an `HWND`
(`IWindowNative`'s `WindowHandle`). Subclass it with `SetWindowSubclass` and make the same call from
the subclass procedure, falling through to `DefSubclassProc` instead of `DefWindowProcW`.

### What listeners hear

- ``/WindowsListeners/DistributedWindowsSessionDelegate/onQueryEndSession(_:)`` for
  `WM_QUERYENDSESSION`. Every listener is asked, those after a refusal too, and the window
  procedure answers `TRUE`, letting the session end, only if every listener allows it. A refusal
  keeps the session going only until the user overrides it, and not at all when the reasons hold
  ``/WindowsListeners/EndSessionReasons/critical``.
- ``/WindowsListeners/DistributedWindowsSessionDelegate/onEndSession(_:reasons:)`` for
  `WM_ENDSESSION`, with whether the session is ending. When it is, the session may end any time
  after the window procedure returns, so a listener finishes its work before it returns.

Both carry the ``/WindowsListeners/EndSessionReasons`` from the message's `lParam`: `.logoff`,
`.closeApplication` (the app uses a file that must be replaced), `.critical`, or none for a
shutdown or restart. The order in which listeners hear a message is unspecified.

To add the window's own answer, combine it with the listeners' after they have heard the query:
return `FALSE` if the window refuses, whatever the listeners said.

### Console programs

A process that loads neither user32.dll nor gdi32.dll hears the session end on the console
instead, as ``/ProcessListeners/StopRequest/ctrlShutdown``. <doc:ListeningToAProcess> says how.

### Linking

The listener's record is in the object file that declares it, and the app never refers to it, so
the module must be linked whole. <doc:LinkingListenerModules> says how, for each build system.
