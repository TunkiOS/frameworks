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

## What is not

- A store: products, receipts, downloads, music subscriptions and Apple Arcade.
- The product, setup and overlay views. They answer that they have nothing to show, and asking for a review shows nothing.
- Transactions and promotion settings from an earlier run.
- Function-like macros: `SKLocalizedString`, `SK_EXTERN_CLASS_AVAILABLE`, `SK_EXTERN_CLASS_AVAILABLE_IOS`,
  `SK_EXTERN_CLASS_AVAILABLE_MAC`.
- Exports that no public header declares, and the Swift interface.

## Checking

```sh
swift test --filter StoreKitPrivateTests
Scripts/test-implemented-framework.sh StoreKit
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh StoreKit
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh StoreKit .build/scaffolds/StoreKit
Scripts/check-scaffold.py StoreKit
```
