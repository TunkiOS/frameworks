# LocalAuthentication

The Objective-C interface is declared in `include/LocalAuthentication` and implemented in Swift
(`@objc @implementation`, in `Sources`). The portable behavior lives in `LocalAuthenticationPrivate`
(`Private`): the context, rights and right store, and environment models.

The headers declare every class, protocol, enumeration and constant of the macOS, iOS, Simulator and
Mac Catalyst SDKs of Xcode 27.3. The Swift API the SDK builds into the framework binary is in
`Sources/Overlay`: the getter `LADomainStateCompanion.availableCompanionTypes` and the `Observable` and
`ObservableObject` conformances of `LAContext`. The Swift package leaves that folder out, so a package
consumer reads the header's `NSNumber` set, as `__availableCompanionTypes`.

## Behavior

The provider models a device with no passcode, no biometric sensor and no companion device.

- Evaluating a policy fails: `LAErrorPasscodeNotSet` for the device-owner policy,
  `LAErrorBiometryNotAvailable` for biometry, `LAErrorCompanionNotAvailable` for companion policies.
  An invalidated context reports `LAErrorInvalidContext`, and `interactionNotAllowed` reports
  `LAErrorNotInteractive`.
- Credentials are remembered per kind for the life of a context.
- A `LARight` cannot be authorized; it ends `LARightStateNotAuthorized`. `LARightStore` keeps saved
  rights in memory for the life of the process. Keys and secrets of a saved right fail with
  `LAErrorAuthenticationFailed` and report no support for any algorithm.
- `LAEnvironment` reports a snapshot with a passcode mechanism that is not set, and delivers
  observer callbacks when the model's snapshot changes.

Real credential verification needs a platform capability not yet defined; the platform layer would
need a user-verification service (passcode state, biometric enrollment, a prompt) and a secret store.

## Deferred exports

The SDK's library also exports names no public header declares: the ratchet and storage classes
(`LARatchet*`, `LAStorage`), the authentication-method classes (`LAAuthenticationMethod*`,
`LAExtractablePassword`), some `_LA*` constants and functions, and the Swift symbols of its private
overlay. They are not part of the documented interface and are not implemented; `Scripts/abi-inventory`
lists them per target in `ABI-UNDOCUMENTED.md`.

## Building and testing

```sh
Scripts/build-framework.sh LocalAuthentication
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh LocalAuthentication
swift test --filter LocalAuthenticationPrivateTests
```

The declarations were written from the installed SDK's declarations and Apple's public
documentation. No Apple implementation source was used.
