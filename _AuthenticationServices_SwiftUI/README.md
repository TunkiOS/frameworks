# _AuthenticationServices_SwiftUI

The Swift overlay of `_AuthenticationServices_SwiftUI`, the module that
adds AuthenticationServices' SwiftUI API. What it provides today is
`WebAuthenticationSession`, its `BrowserSession` (`shared`, `ephemeral`)
and `EnvironmentValues.webAuthenticationSession`, with both
`authenticate` methods. Their declarations are the module's public API
and binary interface; the code behind them is this project's own. No
browser sheet is shown, so a sign-in throws `URLError(.cancelled)` at
once, which callers handle as a person closing the sign-in page.

It is compiled as the module `_AuthenticationServices_SwiftUI` over an
empty C module in `include/` (the SDK ships no headers for it), against
the SDK's SwiftUI and AuthenticationServices:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh _AuthenticationServices_SwiftUI <output directory>

which writes `libswift_AuthenticationServices_SwiftUI.dylib`. It builds
for `x86_64-apple-macos15.0`, `arm64-apple-macos15.0`,
`arm64-apple-ios18.0` and `x86_64-apple-ios18.0-simulator`.

`Scripts/check-overlay.sh` against the SDK's
`_AuthenticationServices_SwiftUI.tbd` reports 101 symbols missing. What
it still lacks:

- `ASAuthorizationResult` (its cases and metadata);
- `AuthorizationController` and `EnvironmentValues.authorizationController`;
- `SignInWithAppleButton` with its `Label` and `Style`, and
  `View.signInWithAppleButtonStyle(_:)`;
- `CredentialDataManager` and `EnvironmentValues.credentialDataManager`;
- `DeliveredVerificationCodesManager` and its environment value;
- `EnvironmentValues.credentialExportManager`,
  `credentialImportManager` and `as_currentPresentationAnchor`;
- `WebAuthenticationSession.BrowserSession.standalone` and the
  `authenticate` overload with a network attribution bundle identifier,
  which the library exports without a public declaration.
