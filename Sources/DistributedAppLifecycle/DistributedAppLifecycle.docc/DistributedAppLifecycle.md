# ``DistributedAppLifecycle``

Spread an app's lifecycle events across the modules that need them.

## Overview

A feature module marks its own delegate as a listener, and the main app's delegate forwards every
event the system sends it to every listener. Listeners are found at run time through LinkerSets,
so no central list names them.

`import DistributedAppLifecycle` imports every module. Each module also has its own documentation and can be
imported on its own.

```swift
import DistributedAppLifecycle

// The LinkerSets kind of app delegate listeners' records: "dapd".
print(LifecycleKind.appDelegate == 0x6461_7064)  // true
```

## Topics

### Forwarding

- <doc:ForwardedMethods>

### Modules

- ``/LifecycleKinds``
- ``/LifecycleListeners``
