# _StoreKit_SwiftUI

The `_StoreKit_SwiftUI` framework, which holds StoreKit's SwiftUI API: the
module that the compiler imports when a file imports both frameworks. It
currently provides the review-request API: `EnvironmentValues.requestReview`
and `RequestReviewAction`. Calling the action does nothing, as there is no
App Store to ask for a review. The declarations are the module's public API
and binary interface; the code behind them is this project's own.

It is compiled as the module `_StoreKit_SwiftUI` against the SDK and the
SwiftUI module:

    FRAMEWORK_TARGET=x86_64-apple-macos15.0 Scripts/build-implemented-framework.sh _StoreKit_SwiftUI <output directory>

which writes `_StoreKit_SwiftUI.framework`, with the Swift module inside. Its
binary has the install name of the SDK's stub:
`/System/Library/Frameworks/_StoreKit_SwiftUI.framework/Versions/A/_StoreKit_SwiftUI`
on macOS and Mac Catalyst, without `Versions/A` on iOS and its simulator. It
builds for `x86_64-apple-macos15.0`, `arm64-apple-macos15.0`,
`arm64-apple-ios18.0` and `x86_64-apple-ios18.0-simulator`.

`Scripts/check-overlay.sh` compares the symbols of
`<output directory>/_StoreKit_SwiftUI.framework/_StoreKit_SwiftUI` with the
SDK's `_StoreKit_SwiftUI.tbd`. What it still lacks is most of the module
(about 1300 symbols):

- `ProductView` and `ProductViewStyle` with its configuration types;
- `SubscriptionStoreView`, `SubscriptionStoreControlStyle` and its
  configuration, `SubscriptionStorePickerStyle` with its layouts and item
  configuration;
- `StoreButton`, `StoreButtonStyle`, `StoreButtonLabel` and their
  configurations;
- the supporting `Product.TaskState` conformances and the `Optional`
  view helpers.
