# SyncServices

The public C and Objective-C interface of SyncServices for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 14 headers, with the declarations the SDK fixes.
- Placeholders for 8 classes and 0 functions (`Sources/Placeholders.m`).
- 24 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject attributedStringForIdentityPropertiesWithNames:inRecord:comparisonRecords:firstLineAttributes:secondLineAttributes:]`, `-[NSObject attributedStringForPropertiesWithNames:inRecord:comparisonRecords:defaultAttributes:]`, `-[NSObject sessionDriver:didNegotiateAndReturnError:]`, `-[NSObject sessionDriver:didPullAndReturnError:]`, `-[NSObject sessionDriver:didPushAndReturnError:]`, `-[NSObject sessionDriver:didReceiveSyncAlertAndReturnError:]`, `-[NSObject sessionDriver:didRegisterClientAndReturnError:]`, `-[NSObject sessionDriver:willFinishSessionAndReturnError:]`, `-[NSObject sessionDriver:willNegotiateAndReturnError:]`, `-[NSObject sessionDriver:willPullAndReturnError:]`, `-[NSObject sessionDriver:willPushAndReturnError:]`, `-[NSObject sessionDriverDidCancelSession:]` and 2 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SyncServices .build/scaffolds/SyncServices
Scripts/check-scaffold.py SyncServices
```
