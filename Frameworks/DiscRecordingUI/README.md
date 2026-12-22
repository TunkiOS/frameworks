# DiscRecordingUI

The public C and Objective-C interface of DiscRecordingUI for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 9 headers, with the declarations the SDK fixes.
- Placeholders for 5 classes and 12 functions (`Sources/Placeholders.m`).
- 9 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSObject burnProgressPanel:burnDidFinish:]`, `-[NSObject burnProgressPanelDidFinish:]`, `-[NSObject burnProgressPanelWillBegin:]`, `-[NSObject eraseProgressPanel:eraseDidFinish:]`, `-[NSObject eraseProgressPanelDidFinish:]`, `-[NSObject eraseProgressPanelWillBegin:]`, `-[NSObject setupPanel:determineBestDeviceOfA:orB:]`, `-[NSObject setupPanel:deviceContainsSuitableMedia:promptString:]`, `-[NSObject setupPanel:deviceCouldBeTarget:]`, `-[NSObject setupPanelDeviceSelectionChanged:]`, `-[NSObject setupPanelShouldHandleMediaReservations:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh DiscRecordingUI .build/scaffolds/DiscRecordingUI
Scripts/check-scaffold.py DiscRecordingUI
```
