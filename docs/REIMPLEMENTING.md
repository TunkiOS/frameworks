# Reimplementing an Objective-C framework

This guide describes how a framework is brought into this repository, from an
empty folder to a drop-in replacement. It covers method and layout. The rules
on sources, quirks, layering and commits are in [AGENTS.md](../AGENTS.md); where
the two differ, AGENTS.md wins.

The work has four phases, and the tree builds after each one:

1. **Inventory**: list what the SDK declares and exports.
2. **Scaffold**: write the headers and placeholder bodies, so the binary
   interface matches before any behavior exists.
3. **Implement**: replace the placeholders, group by group.
4. **Verify**: run the tests and the ABI check, then open the pull request.

## 1. Inventory

Collect the interface from the installed SDKs, for every platform the
framework ships on:

| Source | What it gives |
|---|---|
| The framework's headers | classes, protocols, categories, selectors, properties, enumerations, C functions, constants, availability |
| The framework's `.tbd` | exported symbols, install name, re-exported libraries, per-architecture lists |
| The framework's `.swiftinterface`, if any | the Swift overlay's declarations |

`Scripts/abi-inventory/abi-inventory.py scan --framework <Name> --target <target>`
reads all three through libclang and records availability per target. Its
output stays under `.build/` and is never committed.

Then read Apple's documentation for each class, to learn which members carry
behavior and which are legacy.

## 2. Scaffold

1. **Headers.** Write the headers under `include/<Name>/`. They carry the
   declarations the SDK fixes: names, types, nullability, availability, Swift
   names, enumerator values and record layouts. Give each declaration a short
   `///` comment in our own words.
2. **Placeholders.** Every member that is not written yet gets a generated
   body that stops the program. Exported data gets its real value, because the
   interface fixes it. Generate the placeholders rather than writing them by
   hand, so they can be regenerated after every batch of work and shrink as it
   lands. `Scripts/stub-interface.py` does this for a `.swiftinterface`, and
   `Scripts/appkit-placeholders.py` for AppKit's headers.
3. **Check the ABI.** Build, then run
   `abi-inventory.py build` and `report`. Fix the framework until it has 0
   missing, 0 extra and 0 differing symbols on every target. Commit then,
   before writing any behavior, so that every later change is behavior only.

## 3. Implement

### Where code goes

Each framework has two modules:

- **`<Name>Private`** is plain Swift. It uses no Objective-C runtime, nothing
  from `ObjectiveC`, no `@objc`, and no `NSObject` subclasses, and it builds
  and tests on Linux. Everything that can live here should: state machines,
  geometry and layout arithmetic, parsing and formatting, validation, error
  codes, and model objects. It is also a library product of its own, for Swift
  consumers.
- **The public module** holds the Objective-C interface. Classes are written
  as `@objc @implementation` extensions that keep a model from
  `<Name>Private` and forward to it. Their own code is kept to bridging,
  `NSError` conversion, delegates and target-action, key-value observing,
  archiving, and runtime behavior such as `respondsToSelector:`. Objective-C
  files hold only what Swift cannot express: variadic methods, C functions
  and data with fixed symbol names, and categories on classes declared
  elsewhere. They are guarded with the platform macro, such as
  `#if TARGET_OS_OSX`.

```swift
// Sources/Rights.swift, in the public module
import LocalAuthenticationPrivate

@objc @implementation
extension LARight {
    @nonobjc fileprivate final var model = RightModel()

    var state: LARight.State { LARight.State(rawValue: model.phase.rawValue) ?? .unknown }
}
```

```swift
// Private/Sources/LocalAuthenticationPrivate/Rights.swift, which builds on Linux
public final class RightModel {
    public private(set) var phase = RightPhase.unknown
}
```

A framework never imports another framework's private module. It builds on
the other framework's public interface instead (AGENTS.md, Section 6).

### Working in groups

Split the placeholders into groups by feature, usually one family of headers
each: the text system, controls, menus, windows, printing, accessibility.
Size each group so it can be specified, tested and reviewed on its own. Each
group gets its own branch and its own pull request against `main`, so groups
can be worked on in parallel.

Two kinds of files are touched by every group:

- **Generated files**, such as the placeholder sources and headers. On a
  conflict, take `main`'s version and regenerate it. Never edit them by hand.
- **Shared files** that groups only add to: the umbrella header,
  `Tests/main.swift`, the README and `Package.swift`. On a conflict, keep both
  sides.

When one group merges, rebase each of the others onto `main` and regenerate
its placeholder files before it merges.

### Implementing a member

For each member:

1. Read Apple's documentation, and write the behavior down as test
   expectations: inputs, outputs, errors, defaults and side effects.
2. Where the documentation leaves a doubt, write a small program against the
   SDK that calls Apple's framework with chosen inputs and prints the results.
   That program stays out of the repository; what it observed goes into a
   test. If the behavior is undocumented, mark it with a `QUIRK:` comment
   (AGENTS.md, Section 5).
3. Write the body from that spec, with the logic in `<Name>Private`.
4. Compare `respondsToSelector:` and `instancesRespondToSelector:` with
   Apple's framework for anything a program might probe. Answering a selector
   the system does not answer changes how programs behave.

Some members have nothing behind them here, such as a system panel, a daemon
or hardware. Give each the closest behavior that is honest about it: the
documented "unavailable" error, an empty result, or no effect. List it in the
framework's README as not implemented.

## Tests

| Layer | Location | Runs on | Covers |
|---|---|---|---|
| Private | `Private/Tests/<Name>PrivateTests` (Swift Testing) | macOS and Linux | the logic and its edge cases |
| Public | `Tests/*.swift`, one program run by `Scripts/test-implemented-framework.sh` | Apple platforms | selectors, bridging, nullability, delegates, archiving, constants |

Most tests belong in the private layer: it is fast, it runs on Linux, and it
needs no runtime. Each public class still needs at least one test through its
Objective-C interface. Where possible, the same public test also passes
against Apple's framework, which shows the expectation is right.

A failing test is never weakened or removed to land a change. Failures that
were there before a change are listed by test and line in the pull request.

## 4. Verify

Before a pull request is ready:

1. The framework builds (`Scripts/build-implemented-framework.sh <Name>`).
2. The public tests pass (`Scripts/test-implemented-framework.sh <Name>`).
3. The package tests pass (`Scripts/test-swift-package.sh`), and the private
   tests pass on macOS and on Linux.
4. The framework builds for every other platform it ships on.
5. The ABI report shows 0 missing, 0 extra and 0 differing on every target.
6. The diff has no debugging leftovers.

The commits and the pull request follow AGENTS.md, Section 8. A cancelled CI
job does not count as a pass, so run it again.

## Layout

```
Frameworks/<Name>/
├── README.md                what works, what does not, known gaps
├── include/
│   ├── module.modulemap
│   └── <Name>/              the headers, umbrella header and generated placeholder header
├── Sources/                 @objc @implementation extensions, the few .m files, generated placeholders,
│                            and Overlay/ when the SDK puts the Swift overlay inside the framework binary
├── Kit/<Name>.swift         the package's <Name>Kit target: re-exports <Name>Private and, with the ObjC trait, the Objective-C module
├── Private/
│   ├── Sources/<Name>Private/
│   └── Tests/<Name>PrivateTests/
├── Tests/                   the public test program; main.swift runs every group
└── Dependencies/
```

A Swift overlay that the SDK ships as its own `libswift<Name>.dylib` lives in
`Overlays/<Name>/` instead, because programs bind to it separately from the
framework. `Scripts/check-overlay.sh` checks it against the SDK's `.tbd`.

`Package.swift` lists the framework once, with the frameworks it depends on
and whether it has a private module:

```swift
Framework(name: "<Name>", dependencies: ["QuartzCore"], hasPrivate: true, objcPlatforms: [.macOS])
```
