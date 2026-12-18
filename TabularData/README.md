# TabularData

The Swift overlay of the `TabularData` framework: `DataFrame` and its
`Slice`, `Rows` and `Row`; `Column`, `ColumnSlice`,
`DiscontiguousColumnSlice`, `FilledColumn`, `AnyColumn`, `AnyColumnSlice`
and `ColumnID`; reading and writing CSV and JSON; filtering, sorting,
joins, grouping with its aggregations, summaries and splits; column
arithmetic and statistics; encoding and decoding columns; and the tables
descriptions draw. TabularData is a Swift-only framework, so this is all of
it. Its declarations are the framework's public API and binary interface,
which programs built against the SDK link to; the code behind them is this
project's own, written from the framework's public documentation and
checked against what the system's library produces.

It is compiled as the module `TabularData` with the build script, over an
empty header module (`include/`) that stands in for the Objective-C half
the script expects of a framework:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh TabularData <output directory>

which writes `libswiftTabularData.dylib`. It builds for macOS (x86_64 and
arm64), iOS (arm64) and the iOS simulator (x86_64).

## Matching the ABI

No type in the interface is `@frozen`, so layouts are our own, except what
the interface exposes to inlinable code: `Column`'s storage is
`PackedOptionalsStorage` holding a `PackedOptionalsBuffer` laid out as that
inlinable code expects (a header of capacity, count and nil count, then a
bitmap of present elements, then the elements, each part rounded to
`Alignment.bufferAlignment`), `ColumnSlice` stores `slice` and
`FilledColumn` stores `base` and `defaultValue`. Every `@usableFromInline`
declaration exists. Enum cases are in the interface's order.

What the library prints follows the system's: the box-drawn tables (column
types, row indices, `N more` columns past the line width, `...` past the
row count), number and date formatting, error messages, summary column
names, join column names (`left.`/`right.`), aggregation names (`sum(x)`,
`mean(x)`...) and arithmetic result names (`a+b`, `a*2`).

`Scripts/check-overlay.sh` against the SDK's `TabularData.tbd` reports 8
symbols missing: the witness tables of the generic column types'
conformances to TabularData's own protocols (`Column`, `ColumnSlice` and
`DiscontiguousColumnSlice` to `ColumnProtocol` and
`OptionalColumnProtocol`, `FilledColumn` to `ColumnProtocol`, `RowGrouping`
to `RowGroupingProtocol`). The compiler emits these as patterns
instantiated at run time, because the protocols inherit from the standard
library's; programs ask for the witness table through the conformance
descriptor, which is there.

## Behavior

Compared with the system's TabularData on a Mac (one program run against
each): CSV reading and type inference (integers, then booleans, then
floating point, then ISO 8601 dates, else strings; every reading option),
CSV writing, JSON reading (columns sorted by name, booleans read as
integers unless booleans are asked for, arrays and objects kept as
`JSONSerialization` makes them) and writing, filtering, sorting (stable,
missing values last), grouping and its aggregations, summaries, joins,
slices, rows, type-erased columns and the descriptions print the same.

Where it differs:

- `init(contentsOfSFrameDirectory:)` reads the archive's metadata
  (`dir_archive.ini`, the frame index and its column names) and throws the
  same errors for a missing or bad archive or column, but doesn't decode
  the column segments: for a valid archive it throws
  `SFrameReadingError.unsupportedLayout`.
- Seeded random and stratified splits are reproducible but use this
  project's own generator (SplitMix64), so they pick different rows than
  the system's.
- JSON writing writes `Data` values as base64 strings (the system's raises
  an Objective-C exception).
- `Column.withContiguousStorageIfAvailable` of optional elements returns
  nil (elements are packed, not stored as optionals); the non-optional
  variant gives the elements when none is missing.
- `JSONReadingError.wrongType` names the type asked for; the system's
  names `boolean` when an integer was asked for.
- Some misuse the system traps on is accepted: appending a frame with
  other columns (matched by name, missing ones nil) and a range of a slice
  whose bounds aren't rows of it (intersected).

The library is installed by the script as
`/usr/lib/swift/libswiftTabularData.dylib`; the framework's own install
name is not reproduced.
