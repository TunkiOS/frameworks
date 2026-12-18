# AppIntents

The Swift overlay of the `AppIntents` module, the actions an app offers
Siri, Shortcuts and Spotlight. It provides what an app touches by itself
as it starts: `AppDependencyManager` (with its `Error` type) and the
`AppDependency` property wrapper, which register and look up the
dependencies an app's intents use, by key or by type, and the
`AppShortcutsProvider.updateAppShortcutParameters()` entry point, which
does nothing here. Its declarations are the module's public API and binary
interface, which programs built against the SDK link to; the code behind
them is this project's own. It does not run intents, resolve parameters
or talk to Shortcuts.

It is compiled as the module `AppIntents` over the SDK's headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh AppIntents <output directory>

which writes `libswiftAppIntents.dylib`, installed as
`/usr/lib/swift/libswiftAppIntents.dylib`.

How it works:

- A registration stores a maker under the given key, or under the type's
  identity without one; a later registration replaces it.
- `AppDependency` looks its value up the first time it is read and keeps
  it. A missing registration, a maker that throws and a value of the wrong
  type are fatal errors worded like the cases of `AppDependencyManager.Error`.
  A default is used when nothing is registered.
- Dependencies registered with an asynchronous maker cannot be read here
  (it is a fatal error), as nothing waits for them.
- Some members are declared with `@_silgen_name` so they have the mangled
  names the SDK's overlay exports, which the SDK's interface spells with
  features Swift does not let a plain declaration use.

The SDK has no `libswiftAppIntents.tbd`, so `Scripts/check-overlay.sh`
was run against the framework's own `AppIntents.tbd`: it lists about
19,400 Swift symbols this overlay does not export, nearly all of the
framework: intents, entities, queries, `AppShortcutsProvider` and its
builders, parameter types and results, and the rest of the API the SDK
declares.

Built for all four CI targets (macOS x86_64 and arm64, iOS arm64, and the
x86_64 iOS simulator).
