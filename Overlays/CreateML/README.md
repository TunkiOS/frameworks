# CreateML

The Swift overlay of the `CreateML` module for macOS, written from the API
in the macOS SDK's `CreateML.swiftinterface`. CreateML is a Swift-only
framework, so this is all of it, not an overlay on Objective-C headers. It
replaces the `libswiftCreateML.dylib` Xcode ships as a file and provides
what the SDK's `libswiftCreateML.tbd` exports. The code behind the
declarations is this project's own.

What works, in plain Swift:

- `MLDataValue` and its sequences, dictionaries and multi-arrays, the
  `MLDataValueConvertible` conversions of Swift's types, `MLIdentifier`;
- `MLUntypedColumn` and `MLDataColumn`: element-by-element arithmetic,
  comparisons and logic, masks, `map`, missing values, sorting, slices,
  conversions between types and statistics;
- `MLDataTable`: columns by name, rows, masks, `join`, `group` with every
  aggregator, `pack`/`unpack`, `expand`/`condense`, random, stratified and
  sequence splits, and reading and writing CSV (with all of
  `ParsingOptions`) and JSON;
- the metrics types, including evaluating predictions already in a table
  (`MLClassifierMetrics.__evaluation`, `MLRegressorMetrics.__evaluation`,
  and `MLObjectDetectorMetrics.__evaluation` with average precision at IoU
  0.5 and over 0.5 to 0.95);
- `MLProgress`, `MLCheckpoint`, `MLPhase`, `MLJob`, `MLTrainingSession`,
  `MLTrainingSessionParameters`, `MLModelMetadata`, `MLSplitStrategy`;
- every trainer's `ModelParameters`, options, algorithm and validation
  types, and their data sources' gathering of examples from labeled
  directories, labeled file names, annotation files and tables
  (`labeledImages()`, `labeledSounds()`, `labeledTexts()`, `labeledMedia()`,
  `gatherAnnotatedFileNames()`, `imagesWithObjectAnnotations()`,
  `labeledSensorData(…)`, their `stratifiedSplit`s…).

What throws: training, predicting with and exporting models, which Apple's
CreateML does in its private engine (its private engine).
Every trainer's initializers, `train`, `makeTrainingSession`,
`restoreTrainingSession` and `resume` throw `MLCreateError.generic` saying
training isn't available, and `MLClassifier` and `MLRegressor` too; so no
trainer instance can exist, and their instance members (which would
predict, evaluate or write) are never reached. Extracting features (body
and hand poses from videos and images, processing style-transfer images)
throws the same way. `MLGazetteer` and `MLWordEmbedding` compile their
dictionaries with Natural Language, but Core ML can't load the data Natural
Language writes as a model, where Apple's CreateML wraps it in one of its
own, so their initializers throw too (on a Mac as well); their prediction,
distance and writing code is Swift and would work given a model.

Build:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CreateML <output directory>

which writes `libswiftCreateML.dylib`, installed as
`/usr/lib/swift/libswiftCreateML.dylib`. `arm64-apple-macos15.0` builds too.
CreateML is a macOS-only framework (its types are `@available(iOS,
unavailable)`), so it is not built for iOS or the iOS simulator: the
`platform` file says `macosx`, and the SDK for iOS rejects the declarations.

There are no Objective-C headers to compile the module over, so
`include/module.modulemap` is an empty module of the name, and
`swiftc-flags` has the linker drop the SDK's `CreateML.framework`, which the
build script links but nothing uses. The library links Foundation, Combine,
CoreGraphics, CoreML, NaturalLanguage and TabularData, so the TabularData
overlay is needed for this to load.

The trainers' files in `Sources/Trainers` were derived from the interface's
declarations (signatures, cases, stored properties, defaults) and then
finished by hand; the rest is written by hand.

`Scripts/check-overlay.sh` against the SDK's `libswiftCreateML.tbd` reports
166 missing, built for x86_64:

- 161 symbols of Apple-private SPI with no public declaration:
  `MLFewShotSoundClassifier` and `DataSourceIssue`;
- the `diagnose()` of the text, sound and object detector data sources,
  which returns `DataSourceIssue`s;
- two protocol witness tables of `Array`'s and `Dictionary`'s conditional
  `MLDataValueConvertible` conformances: today's compiler emits a pattern the
  runtime instantiates from the conformance descriptor, which is there.

Global strings of the older bridge to the training engine are exported by
their addressors (`Sources/Core/Keys.swift`), since a library-evolution
module's globals are reached through accessors, and the default arguments of
`_Model`'s methods are `@_silgen_name` functions, since today's compiler
emits default arguments into callers.

Differences from Apple's:

- `MLDataTable.write(to:)` writes a directory with `table.json`, which
  `init(contentsOf:)` reads back; it doesn't read or write Apple's binary
  table directories;
- `stratifiedSplit` returns the table with a column `split` holding each
  row's part;
- `group`'s columns are named "Sum of x", "Count" and so on;
- `show()` and `show(_:)` give text, with no image;
- `MLSplitStrategy.automatic` trains on all examples below 50 and on 95%
  from 50 on.
