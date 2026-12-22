# UserNotifications

The public C and Objective-C interface of UserNotifications for 64-bit macOS, over the platform layer: its desktop extension
shows notifications, and its permissions extension asks the person whether a program may show them.

## What is here

- 17 headers, with the declarations the SDK fixes, and API notes that make `UNError` in Swift.
- `UNUserNotificationCenter`: permission, requests now or at a trigger's time, pending and delivered notifications,
  categories, and the delegate's methods for a notification that comes and one that the person chooses.
- Contents, sounds, attachments, triggers, actions, categories, requests and responses, which can be copied and archived.
- `UserNotificationsPrivate`, which builds without Objective-C: when triggers come, the service that keeps requests, and the
  protocol of what shows notifications.

## How it behaves

- `Sources/Platform.swift` opens the library that `TKP_PLATFORM_LIBRARY` names, or `libTunkiPlatform.dylib`. Without one, or
  without the permissions extension, notifications are allowed. Without the desktop extension they are kept with the delivered
  ones but not shown.
- This framework can't tell whether a program is in front. The delegate's `willPresent` method is always asked, and without it
  notifications are shown.
- A notification that the delegate wants neither as a banner nor in the list isn't kept with the delivered ones.

## What is not

- Requests that outlast the program, notifications from servers, and running service and content extensions.
- Sounds, badges, pictures of attachments, and the options of actions and categories. An attached file isn't checked or moved.
- Texts that a person writes in a notification: such an action's response has an empty text.
- Knowing that a notification was dismissed, as the platform layer doesn't tell that from one that went by itself.
- Strings are localized when they are made, and not when the notification is delivered.
- Archives of the system's classes: ours have their own keys.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh UserNotifications
swift test --filter UserNotificationsPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh UserNotifications .build/scaffolds/UserNotifications
Scripts/check-scaffold.py UserNotifications
```

Building needs the platform layer's headers: see `Scripts/build-implemented-framework.sh`.
