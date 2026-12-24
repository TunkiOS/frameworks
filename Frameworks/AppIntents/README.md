# AppIntents

The public C and Objective-C interface of AppIntents for 64-bit macOS, and a small part of its Swift API.
Nothing in the C and Objective-C interface has behavior yet: every function and method stops the program
when it is called.

## What is here

- 1 header, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).
- It re-exports RelevanceKit, as the system's does.
- Part of the Swift API (`Sources/Overlay`), described below.

## Swift API

The Swift API of the `AppIntents` module is the actions an app offers Siri, Shortcuts and Spotlight. The
Swift sources are in `Sources/Overlay` and are compiled into the framework's binary with the Objective-C
ones. They provide what an app touches by itself as it starts: `AppDependencyManager` (with its `Error`
type) and the `AppDependency` property wrapper, which register and look up the dependencies an app's
intents use, by key or by type, and the `AppShortcutsProvider.updateAppShortcutParameters()` entry point,
which does nothing here. The declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this project's own. It does not run
intents, resolve parameters or talk to Shortcuts.

How it works:

- A registration stores a maker under the given key, or under the type's identity without one; a later
  registration replaces it.
- `AppDependency` looks its value up the first time it is read and keeps it. A missing registration, a
  maker that throws and a value of the wrong type are fatal errors worded like the cases of
  `AppDependencyManager.Error`. A default is used when nothing is registered.
- Dependencies registered with an asynchronous maker cannot be read here (it is a fatal error), as
  nothing waits for them.
- Some members are declared with `@_silgen_name` so they have the mangled names the SDK's stub lists,
  which the SDK's interface spells with features Swift does not let a plain declaration use.

`Scripts/check-overlay.sh`, with the framework's binary (`<output directory>/AppIntents.framework/AppIntents`)
as its first argument, compares the Swift symbols with the SDK's `AppIntents.tbd`. Run against that stub,
it lists about 19,400 Swift symbols that are not exported, nearly all of the framework: intents, entities,
queries, `AppShortcutsProvider` and its builders, parameter types and results, and the rest of the API
the SDK declares.

The Swift sources build for all four CI targets (macOS x86_64 and arm64, iOS arm64, and the x86_64 iOS
simulator).

## What is not

- Exports that no public header declares, and the Swift API beyond what is described above.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AppIntents .build/scaffolds/AppIntents
Scripts/check-scaffold.py AppIntents
```
