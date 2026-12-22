# SecurityInterface

The public C and Objective-C interface of SecurityInterface for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 10 headers, with the declarations the SDK fixes.
- Placeholders for 8 classes and 0 functions (`Sources/Placeholders.m`).
- 4 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports SecurityFoundation, as the system's does.

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject authorizationViewCreatedAuthorization:]`, `-[NSObject authorizationViewDidAuthorize:]`, `-[NSObject authorizationViewDidDeauthorize:]`, `-[NSObject authorizationViewDidHide:]`, `-[NSObject authorizationViewReleasedAuthorization:]`, `-[NSObject authorizationViewShouldDeauthorize:]`, `-[NSObject certificatePanelShowHelp:]`, `-[NSObject chooseIdentityPanelShowHelp:]`.
- Declarations the SDK's stub does not export are declared only: `SFChooseIdentityTableCellView`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SecurityInterface .build/scaffolds/SecurityInterface
Scripts/check-scaffold.py SecurityInterface
```
