# DeclaredAgeRange

The `DeclaredAgeRange` framework: `AgeRangeService` with
its error, declaration, parental-controls, age-range, response and
regulatory-feature types, `requestAgeRange(ageGates:...)` taking an
`NSWindow` on macOS and a `UIViewController` on iOS,
`isEligibleForAgeFeatures`, `requiredRegulatoryFeatures`, and the SwiftUI
environment actions `requestAgeRange` and `showSignificantUpdateAcknowledgment`.
Its declarations are the module's public API and binary interface, which
programs built against the SDK link to; the code behind them is this
project's own.

There is no account behind this implementation, so no age range is ever
shared: requests throw `AgeRangeService.Error.notAvailable`, the device
reports itself as not eligible for age features, and no regulatory
feature is required.

It is built with:

    FRAMEWORK_TARGET=x86_64-apple-macos15.0 Scripts/build-implemented-framework.sh DeclaredAgeRange <output directory>

which writes `DeclaredAgeRange.framework`, with the Swift module inside.
Its binary has the install name the SDK's stub has:
`/System/Library/Frameworks/DeclaredAgeRange.framework/Versions/A/DeclaredAgeRange`
on macOS and Mac Catalyst,
`/System/Library/Frameworks/DeclaredAgeRange.framework/DeclaredAgeRange`
on iOS and its simulator.

The significant-update acknowledgment (`AgeRangeService.showSignificantUpdateAcknowledgment`
and the matching environment action) exists on iOS only, as in the SDK.
All four targets (x86_64 and arm64 macOS, arm64 iOS, x86_64 iOS simulator)
build.

`Scripts/check-overlay.sh` compares the symbols of
`<output directory>/DeclaredAgeRange.framework/DeclaredAgeRange` with the
SDK's `DeclaredAgeRange.tbd`. What it still lacks is the `AgeRangeService.userAge`
getter (with its property descriptor and async function pointer), which the
library exports without a declaration in the SDK's interface.
