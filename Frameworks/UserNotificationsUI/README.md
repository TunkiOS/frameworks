# UserNotificationsUI

The public C and Objective-C interface of UserNotificationsUI for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 2 headers, with the declarations the SDK fixes.
- Placeholders for 0 classes and 0 functions (`Sources/Placeholders.m`).

## What is not

- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `-[NSExtensionContext dismissNotificationContentExtension]`, `-[NSExtensionContext mediaPlayingPaused]`, `-[NSExtensionContext mediaPlayingStarted]`, `-[NSExtensionContext notificationActions]`, `-[NSExtensionContext performNotificationDefaultAction]`, `-[NSExtensionContext setNotificationActions:]`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh UserNotificationsUI .build/scaffolds/UserNotificationsUI
Scripts/check-scaffold.py UserNotificationsUI
```
