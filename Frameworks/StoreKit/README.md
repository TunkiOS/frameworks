# StoreKit

What an app sells, its payments, and what it says of ads. There is no store here: nothing is for sale, no payment is allowed, and
apps are told so in the ways that they already handle.

## What is here

- `StoreKitPrivate`: the states of a payment queue's transactions, and the rules for ads and conversion values. It builds and is
  tested on Linux.
- `SKPaymentQueue`: a payment is purchasing, then fails with `SKErrorPaymentNotAllowed`, and stays until the app finishes it.
  Restoring finds nothing.
- `SKProductsRequest` answers that every identifier is invalid. The other requests fail.
- `SKAdNetwork`, on iOS and Mac Catalyst, checks what it is given and reports to nobody.

## Swift API

StoreKit 2's `Product` (with its purchase options, results and errors, and `SubscriptionInfo`), `Transaction` and its sequences,
`VerificationResult`, `AppStore`, `AppTransaction`, `Storefront`, `Message`, `StoreKitError` and `InvalidRequestError`. Its
declarations are the module's public API and binary interface, which programs built against the SDK link to; the code behind them is
this project's own. The Swift sources are in `Sources/Overlay` and are compiled into the framework's binary with the Objective-C
ones.

There is no store behind it: nothing has been bought, no product is for sale, no storefront is known, every sequence ends at once,
and a purchase ends as cancelled. A program that only checks what has been bought therefore runs and finds nothing.

The members that take a `UIWindowScene` (`AppStore.requestReview(in:)` and `Message.display(in:)`) exist only where UIKit does, so
not on macOS.

What it still lacks: `Scripts/check-overlay.sh`, with the framework's binary (`<output directory>/StoreKit.framework/StoreKit`) as
its first argument and the SDK's `StoreKit.tbd` as its second, reports 2,148 Swift symbols missing for arm64 macOS. Newer StoreKit API
(offers, subscription renewal details beyond the group identifier and current product, refund and subscription-management requests,
the SwiftUI views) is not declared.

## What is not

- A store: products, receipts, downloads, music subscriptions and Apple Arcade.
- The product, setup and overlay views. They answer that they have nothing to show, and asking for a review shows nothing.
- Transactions and promotion settings from an earlier run.
- Function-like macros: `SKLocalizedString`, `SK_EXTERN_CLASS_AVAILABLE`, `SK_EXTERN_CLASS_AVAILABLE_IOS`,
  `SK_EXTERN_CLASS_AVAILABLE_MAC`.
- Exports that no public header declares, and the Swift API that `Swift API` above lists as not declared.

## Checking

```sh
swift test --filter StoreKitPrivateTests
Scripts/test-implemented-framework.sh StoreKit
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh StoreKit
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh StoreKit .build/scaffolds/StoreKit
Scripts/check-scaffold.py StoreKit
```
