# SafariServices

The public C and Objective-C interface of SafariServices for 64-bit macOS, and most of the one for iOS and Mac Catalyst, which is another one.
No web page can be drawn here and there is no Safari.

## Behavior

- `SFSafariViewController` keeps its settings, names the page and can be closed. When it appears, it opens the page in the system's browser
  through UIKit, and tells its delegate whether that worked.
- `SFContentBlockerManager` answers that there is no such extension. `SSReadingList` has no list to give, and `SFAuthenticationSession` never starts.
- Everything else that only macOS has, the extensions of Safari, stops the program when it is called.

## What is here

- 20 headers for macOS and 7 for iOS and Mac Catalyst, with the declarations the SDK fixes.
- Placeholders for 13 classes and 0 functions (`Sources/Placeholders.m`).
- The constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Function-like macros: `SF_AVAILABLE_MAC_SAFARI`, `SF_CLASS_AVAILABLE_MAC_SAFARI`, `SF_DEPRECATED_MAC_SAFARI`, `SF_DEPRECATED_MAC_SAFARI_10_0_11_0`, `SF_ENUM_AVAILABLE_MAC_SAFARI`.
- For iOS: `SFAddToHomeScreenActivityItem`, `SFSafariExtensionManager`, `SFSafariExtensionState` and `SFSafariSettings`.
- Constants whose value could not be read here: `_SFSafariServicesAvailable`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh SafariServices .build/scaffolds/SafariServices
Scripts/check-scaffold.py SafariServices
Scripts/test-implemented-framework.sh SafariServices
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh SafariServices
```
