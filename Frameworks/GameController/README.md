# GameController

Gamepads, as the platform library reports them, and the controllers that a program makes itself.

## Layout

- `include/GameController`: the declarations the SDK fixes.
- `Private/Sources/GameControllerPrivate`: which elements each kind of controller has, how their values change together, what
  a gamepad's report means for them, the archived formats, and which controller is the current one. It builds on Linux.
- `Sources`: the classes, in Objective-C. `Bridge.swift` connects them to the private module, and `Platform.swift` to the
  platform library's input extension.

## Behavior

- A gamepad is a `GCController` with an extended gamepad, or a `GCXboxGamepad` if its name says so. South, east, west and
  north are A, B, X and Y; start is the menu button, and also calls `controllerPausedHandler`; back is the options button.
- Controllers are looked for on the main thread, from when the program starts. The one that was used last is the current one.
- Handlers run on the controller's `handlerQueue`, in the order of the changes.
- `GCControllerLiveInput` has the same elements, and a queue of states that say what changed.
- Controllers made with `controllerWithExtendedGamepad` and `controllerWithMicroGamepad`, captures and archived gamepads keep
  the values that a program sets.

- `GCVirtualController` works for a configuration that is hidden: the program moves it with `setValue:forButtonElement:` and
  `setPosition:forDirectionPadElement:`, and it is a controller as any other.

## Not implemented

- The controls that a `GCVirtualController` draws on the screen. Connecting one that isn't hidden fails.
- Battery, light, motors, motion, touchpads and paddles of a gamepad, which the platform doesn't report.
- Keyboards, mice and racing wheels: none is ever connected.
- `shouldMonitorBackgroundEvents` is kept, but whether a program in the background gets reports is up to the platform.
- Remapped elements, and the settings of the home button.
- `GCStylus`, `GCDeviceType` and spatial accessories, which macOS and iOS don't have.
- Exports that no public header declares, and the Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh GameController
Scripts/test-implemented-framework.sh GameController
swift test --filter GameControllerPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh GameController .build/scaffolds/GameController
Scripts/check-scaffold.py GameController
```
