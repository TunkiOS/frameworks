# _StoreKit_SwiftUI

The Swift overlay of the `_StoreKit_SwiftUI` module, the SwiftUI side of
StoreKit that the compiler imports when a file imports both frameworks. It
currently provides the review-request API: `EnvironmentValues.requestReview`
and `RequestReviewAction`. Calling the action does nothing, as there is no
App Store to ask for a review. The declarations are the module's public API
and binary interface; the code behind them is this project's own.

It is compiled as the module `_StoreKit_SwiftUI` over SDK headers and the
SwiftUI module:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh _StoreKit_SwiftUI <output directory>

which writes `libswift_StoreKit_SwiftUI.dylib`, installed as
`/usr/lib/swift/libswift_StoreKit_SwiftUI.dylib`. It builds for
`x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0` and
`x86_64-apple-ios18.0-simulator`. The build warns that it links the SDK's
`_StoreKit_SwiftUI` framework without using its symbols; that is expected.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`_StoreKit_SwiftUI.tbd`. What it still lacks is most of the module (about
1300 symbols):

- `ProductView` and `ProductViewStyle` with its configuration types;
- `SubscriptionStoreView`, `SubscriptionStoreControlStyle` and its
  configuration, `SubscriptionStorePickerStyle` with its layouts and item
  configuration;
- `StoreButton`, `StoreButtonStyle`, `StoreButtonLabel` and their
  configurations;
- the supporting `Product.TaskState` conformances and the `Optional`
  view helpers.
