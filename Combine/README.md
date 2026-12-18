# Combine

The Swift overlay of the `Combine` module: publishers and subscribers,
`Subject`s (`PassthroughSubject`, `CurrentValueSubject`), `Future`,
`Just`, `Record`, `Deferred`, `Empty`, `Fail`, the `Publishers` operators
(`map`, `filter`, `flatMap`, `merge`, `zip`, `combineLatest`, `throttle`,
`debounce`, `timeout`, `share` and the rest), `Subscribers.Sink` and
`Subscribers.Assign`, `AnyPublisher`, `AnySubscriber`, `AnyCancellable`,
`Scheduler` with `ImmediateScheduler`, `ObservableObject` and `@Published`,
and the `async` sequence bridge for publishers. Its declarations follow the
SDK's interface, so programs built against Combine bind to it by the same
Swift symbols.

## Third-party code

This module is the [OpenCombine](https://github.com/OpenCombine/OpenCombine)
project, by Sergej Jaskiewicz and its contributors, released under the MIT
license (see `LICENSE`, which is kept as shipped). Its copyright notice and
file headers are unchanged. It was taken from commit 1c6f02c, without its
`.gyb` templates (the generated files are kept; the `GENERATED-` prefix
marks them), plus these files from the
[OpenSwiftUIProject fork](https://github.com/OpenSwiftUIProject/OpenCombine),
also MIT: `Publishers.CombineLatest` and `Publishers.Merge` (which the
original lacks), `Publishers.Zip`, `Publishers.Throttle`,
`Subscribers.Demand` and `Helpers/Violations.swift`.

Changes made for compatibility with the SDK's binary interface:

- `OpenCombine.` qualifiers are `Combine.`.
- Types the SDK declares `@frozen` or `@_fixed_layout` are declared so.
- `@inlinable` is removed: programs already carry the SDK's inlinable
  code and only need the `@usableFromInline` declarations it calls.
- `Result.Publisher` and `Optional.Publisher` are nested where the SDK
  nests them.

Changes made to build with `Scripts/build-overlay.sh`:

- `include/` holds the helper header and its module map, plus an empty
  header that makes `Combine` a module the build can import underneath the
  Swift one.
- `Sources/CombineHelpers.c` implements the helper functions the header
  declares (identifiers, the two lock types, the debugger break) with
  `os_unfair_lock` and `pthread`, because the build compiles C but not C++.
  `Helpers/COpenCombineHelpers.cpp` is the original implementation, left
  as shipped and not built.

## Building

It is compiled as the module `Combine`:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Combine <output directory>

which writes `libswiftCombine.dylib`, installed as
`/usr/lib/swift/libswiftCombine.dylib`. It builds for macOS (x86_64 and
arm64), iOS, and the iOS simulator.

## What is missing

The SDKs installed here carry neither a `Combine.swiftinterface` nor a
`libswiftCombine.tbd`, so the exported symbols could not be compared with
`Scripts/check-overlay.sh`, and the declarations have not been checked
against the SDK's interface in this repository. Operators the SDK has and
OpenCombine lacks, or declares differently, will show up as missing symbols
once a reference is available.
