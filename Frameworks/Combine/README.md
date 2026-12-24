# Combine

The `Combine` framework, which is Swift alone: publishers and subscribers,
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

Changes made to build as a framework:

- `InternalHeaders/` holds the helper header and its module map. They are
  on the compiler's path only, and the Swift sources import the module for
  their implementation only (`@_implementationOnly`), so a program that
  imports Combine needs neither.
- `Sources/CombineHelpers.c` implements the helper functions the header
  declares (identifiers, the two lock types, the debugger break) with
  `os_unfair_lock` and `pthread`, because the build compiles C but not C++.
  `Helpers/COpenCombineHelpers.cpp` is the original implementation, left
  as shipped and not built.

## Building

    FRAMEWORK_TARGET=arm64-apple-macos15.0 Scripts/build-implemented-framework.sh Combine <output directory>

writes `Combine.framework`, with the Swift module inside and the install
name the SDK's stub has:
`/System/Library/Frameworks/Combine.framework/Versions/A/Combine` on macOS
and Mac Catalyst, `/System/Library/Frameworks/Combine.framework/Combine`
on iOS and its simulator. It builds for all of them, on x86_64 and arm64.

`Tests/` is written with Swift Testing. Each test states what the system's
Combine was seen to do, and passes against this one.

## What is missing

Compared with the macOS SDK's stub of Combine (arm64), with

    CHECK_ARCH=arm64 Scripts/check-overlay.sh <output directory>/Combine.framework/Combine \
        "$(xcrun --sdk macosx --show-sdk-path)/System/Library/Frameworks/Combine.framework/Combine.tbd"

182 of the stub's 2,129 Swift symbols are not exported here; the command
lists them. Most are members OpenCombine does not have or declares
differently: `Publishers.Label` and `Publisher.label`, `Published`'s and
`_ObservableObjectProperty`'s `objectWillChange`, the box classes behind
`AnyPublisher` and `AnySubscriber`, `CombineIdentifier.value`, and one or
two symbols each of some thirty publishers.

It also exports what the stub does not: six Swift symbols, and the eleven
`opencombine_` helper functions.
