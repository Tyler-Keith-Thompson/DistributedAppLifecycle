# Planted bugs for LifecycleKinds; run with `just mutate LifecycleKinds`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in
# Sources/LifecycleKinds/<file> (or `nth=` picks one), and mode="stmt" replaces whole statements
# rather than an expression. Every mutant must be caught; one that survives needs a test, or a note
# here saying why it is equivalent to the original.
#
# Known equivalent mutants (they survive by design): none.

TESTS = ["LifecycleKindsTests"]

K = "LifecycleKind.swift"

MUTANTS = [
    # A letter off by one: "dapc".
    Mutant("appdelegateletter", K, "0x6461_7064", "0x6461_7063"),
    # The bytes in little-endian order: "dpad".
    Mutant("appdelegatebyteorder", K, "0x6461_7064", "0x6470_6164"),
    Mutant("scenedelegateletter", K, "0x6473_636E", "0x6473_636F"),
    # Scene listeners filed under the app delegate's kind.
    Mutant("scenedelegateisapp", K, "0x6473_636E", "0x6461_7064"),
    Mutant("watchdelegateletter", K, "0x6477_6B64", "0x6477_6B65"),
    Mutant("watchdelegateisapp", K, "0x6477_6B64", "0x6461_7064"),
    Mutant("macdelegateletter", K, "0x646D_6164", "0x646D_6165"),
    Mutant("macdelegateisapp", K, "0x646D_6164", "0x6461_7064"),
    Mutant("processdelegateletter", K, "0x6470_7263", "0x6470_7264"),
    Mutant("processdelegateisapp", K, "0x6470_7263", "0x6461_7064"),
    Mutant("activitydelegateletter", K, "0x6461_6374", "0x6461_6375"),
    Mutant("activitydelegateisapp", K, "0x6461_6374", "0x6461_7064"),
    Mutant("androidapplicationdelegateletter", K, "0x6461_6E61", "0x6461_6E62"),
    # Application listeners filed under the activity listeners' kind.
    Mutant("androidapplicationdelegateisactivity", K, "0x6461_6E61", "0x6461_6374"),
    Mutant("sessiondelegateletter", K, "0x6473_6573", "0x6473_6574"),
    # Session listeners filed under the process listeners' kind.
    Mutant("sessiondelegateisprocess", K, "0x6473_6573", "0x6470_7263"),
]
