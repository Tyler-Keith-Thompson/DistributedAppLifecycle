import LinkerSets

// Records in a shared library no program links: LifecycleListenersDynamicTests opens it with
// `dlopen` after its family's first event (a dynamic product of Examples/Package.swift, and
// :SharedLibrary under Bazel), and nothing else opens it. The kind is "dtll", which the test
// program also writes one record of.
//
// Each record stores a String, the listener's name, rather than a listener type: a type's
// protocol would come from this library's own copy of the module declaring it, which the test
// program's copy doesn't match, so the record would be read as a type it doesn't store. String
// comes from the standard library, which both share.

/// The library's listener records.
enum LateListeners {
    /// The name of the listener this library adds to the "dtll" family.
    @LinkerSetEntry(kind: 0x6474_6C6C)  // "dtll"
    static let late = "late"
}
