# StoreKit

The Swift overlay of the `StoreKit` module: StoreKit 2's `Product`
(with its purchase options, results and errors, and `SubscriptionInfo`),
`Transaction` and its sequences, `VerificationResult`, `AppStore`,
`AppTransaction`, `Storefront`, `Message`, `StoreKitError` and
`InvalidRequestError`. Its declarations are the module's public API and
binary interface, which programs built against the SDK link to; the code
behind them is this project's own. There is no store behind it: nothing
has been bought, no product is for sale, no storefront is known, every
sequence ends at once, and a purchase ends as cancelled. A program that
only checks what has been bought therefore runs and finds nothing.

It is compiled as the module `StoreKit` over the SDK's StoreKit headers:

    OVERLAY_TARGET=arm64-apple-ios18.0 Scripts/build-overlay.sh StoreKit <output directory>

which writes `libswiftStoreKit.dylib`, installed as
`/usr/lib/swift/libswiftStoreKit.dylib`. All four targets build:
`x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0`
and `x86_64-apple-ios18.0-simulator`. The members that take a
`UIWindowScene` (`AppStore.requestReview(in:)` and `Message.display(in:)`)
exist only where UIKit does, so not on macOS.

What it still lacks: the SDK ships no `libswiftStoreKit.tbd`, so
`Scripts/check-overlay.sh` has nothing to compare against and the exported
symbols have not been checked. Newer StoreKit API (offers, subscription
renewal details beyond the group identifier and current product, refund and
subscription-management requests, the SwiftUI views) is not declared, and
the Objective-C classes (`SKPaymentQueue` and the rest) are the SDK's own.
