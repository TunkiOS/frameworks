# PushKit

The documented Objective-C interfaces are declared in `include/PushKit` and
implemented with Swift `@objc @implementation`. The portable registration
state and unavailable notification values live in `PushKitPrivate`, a direct
SwiftPM library product for Darwin and Linux.

The framework records the selected notification categories, callback queue and
weak delegate. A push service is unavailable, so no token is generated and no
notification is delivered. Credentials and payloads use empty values, and the
VoIP metadata does not request call reporting.

## Verification

- `Scripts/check-pushkit-abi.sh` compares the current SDK declaration and export
  manifests and native install names for all seven target triples.
- `Scripts/test-pushkit.sh` exercises the native Swift interface and a separately
  SDK-compiled Objective-C client, including method encodings, protocol
  requirements, class identity, weak delegate lifetime and copied registration
  types.
- `swift test --filter PushKitPrivateTests` tests the shared registration state.

The macOS SDK has 21 applicable documented declarations and 9 documented
exports. The iOS, simulator and Catalyst SDKs each have 24 declarations and 11
exports. The audit has no missing declarations, mismatches, missing documented
exports or skipped headers. The SDK does not supply additional Swift overlay
symbols.

Seven undocumented exports are deferred on each target: the class and
metaclass names for `PKPublicChannel` and
`PKUserNotificationsRemoteNotificationServiceConnection`, and the data symbols
`PKNonMacTokenName`, `PKPushIncomingCallReportedNotification` and
`PKPushTypeUserNotifications`.

The API is based on the public SDK declarations and exported names. Behavior
uses the original portable unavailable-service implementation.
