# AuthenticationServices

[AuthenticationServices](https://developer.apple.com/documentation/authenticationservices): signing in to programs and websites, and
giving credentials to those who ask.

## Layout

- `include/AuthenticationServices`: the declarations the SDK fixes.
- `Private/Sources/AuthenticationServicesPrivate`: which addresses end a sign-in on the web. It builds on Linux.
- `Sources`: the classes.

## Behavior

- Credentials, identities and requests (password, passkey and one-time code) keep what they are given. Their archives have Apple's keys.
- `ASCredentialIdentityStore` is off: it is empty, and changes fail with `ASCredentialIdentityStoreErrorCodeStoreDisabled`.
- `ASWebAuthenticationSessionCallback` matches the addresses Apple's does, except that a page must be asked for over HTTPS. Apple's
  takes HTTP too.
- `ASWebAuthenticationSession` never starts, because there is no web browser: `canStart` and `start` answer false.

## Not implemented

These stop the program (`Sources/Placeholders.m`):

- `ASAuthorizationController` with its providers, requests and credentials, and Sign in with Apple and its button.
- What a program that provides credentials runs in: its view controller and extension context.
- The extensions of passkeys (`...ExtensionInput` and `...ExtensionOutput`).

There is no Swift interface either.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AuthenticationServices
swift test --filter AuthenticationServicesPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh AuthenticationServices .build/scaffolds/AuthenticationServices
Scripts/check-scaffold.py AuthenticationServices
```
