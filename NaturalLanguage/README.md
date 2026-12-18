# NaturalLanguage

The Swift overlay of the `NaturalLanguage` module: the refined API over
Natural Language's Objective-C classes. `NLTokenizer`, `NLTagger` and
`NLContextualEmbeddingResult` take and return ranges of a `String`'s
indices; `NLEmbedding`, `NLModel` and `NLLanguageRecognizer` take and
return vectors, distances and scores as Swift numbers. These wrap the
methods the SDK's headers mark `NS_REFINED_FOR_SWIFT`. Its declarations
are the module's public API and binary interface; the code behind them is
this project's own.

It is compiled as the module `NaturalLanguage` over the SDK's
Objective-C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh NaturalLanguage <output directory>

which writes `libswiftNaturalLanguage.dylib`, installed as
`/usr/lib/swift/libswiftNaturalLanguage.dylib`. It builds for macOS
(x86_64, arm64), iOS and the iOS simulator. `swiftc-flags` gives the
library the `_swift_FORCE_LOAD_$_swiftNaturalLanguage` symbol that
programs built against the overlay reference.

A range the framework returns that doesn't fall on the string's
characters (`NSNotFound`, or one splitting a character) becomes the
nearest range of the string's UTF-16 indices rather than a trap.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftNaturalLanguage.tbd`: nothing is missing.
