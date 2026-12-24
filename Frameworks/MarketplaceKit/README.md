# MarketplaceKit

The `MarketplaceKit` framework, which the SDK has in Swift alone, for the
part of its API that programs commonly query: `AppDistributor` (where the running app was
installed from, with its region of eligibility) and the `AppleItemID` type
alias. Its declarations are the module's public API and binary interface,
which programs built against the SDK link to; the code behind them is this
project's own. `AppDistributor.current` always reports `.appStore` and
`eligibilityRegion` is always `nil`.

It is built as `MarketplaceKit.framework`, with the install name the SDK's
has:

    FRAMEWORK_TARGET=arm64-apple-ios18.0 Scripts/build-implemented-framework.sh MarketplaceKit <output directory>

MarketplaceKit exists only in the iOS SDK. It builds for
`arm64-apple-ios18.0` and `x86_64-apple-ios18.0-simulator`; for the macOS
targets the SDK has no such module, so they do not build.

`Scripts/check-overlay.sh`, with
`<output directory>/MarketplaceKit.framework/MarketplaceKit` as its first
argument, compares its symbols with the SDK's `MarketplaceKit.tbd`. What it still lacks (about 1,870 symbols):

- `AppLibrary`, its `App` class with `Metadata` and `Installation`, and
  their members;
- `MarketplaceKitError` and the other types the framework's inlined code
  names;
- the framework's internal types (restore, passbook provisioning and
  logging helpers) that its own exports include.
