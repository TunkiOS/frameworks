# SecurityInterface

The public C and Objective-C interface of SecurityInterface for 64-bit macOS: the panels that show certificates and identities. None is
shown here, so programs go on as if the user had closed them.

## What is here

- 10 headers, with the declarations the SDK fixes.
- The panels (`Sources/Panels.m`). They keep what is set on them and end at once: the certificate panel with `NSModalResponseOK`, and
  the trust, identity and keychain settings panels with `NSModalResponseCancel`, so that nothing is trusted, chosen or changed. A
  sheet's delegate hears so on the main queue.
- `SFCertificateView`, which keeps its certificate, policies and switches and draws nothing.
- Placeholders for 3 classes (`Sources/Placeholders.m`): `SFAuthorizationPluginView`, `SFAuthorizationView` and `SFKeychainSavePanel`.
  Their methods stop the program.
- 4 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports SecurityFoundation, as the system's does.

## What is not

- `SFCertificateView` never posts `SFCertificateViewDisclosureStateDidChange`, since nobody can open its parts. The system's ignores
  some switches while it has no certificate; this one keeps them.
- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject authorizationViewCreatedAuthorization:]`, `-[NSObject authorizationViewDidAuthorize:]`, `-[NSObject authorizationViewDidDeauthorize:]`, `-[NSObject authorizationViewDidHide:]`, `-[NSObject authorizationViewReleasedAuthorization:]`, `-[NSObject authorizationViewShouldDeauthorize:]`, `-[NSObject certificatePanelShowHelp:]`, `-[NSObject chooseIdentityPanelShowHelp:]`.
- Declarations the SDK's stub does not export are declared only: `SFChooseIdentityTableCellView`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh SecurityInterface
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SecurityInterface .build/scaffolds/SecurityInterface
Scripts/check-scaffold.py SecurityInterface
```
