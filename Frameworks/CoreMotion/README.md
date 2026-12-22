# CoreMotion

How a device moves: its accelerometer, gyroscope, magnetometer and barometer, as the platform library reports them, and the attitude
that follows from them.

## Layout

- `include/CoreMotion`: the declarations the SDK fixes.
- `Private/Sources/CoreMotionPrivate`: attitudes, how the sensors' readings become one, how often readings are passed on, and altitudes
  from pressures. It builds on Linux.
- `Sources`: the classes, in Objective-C. `Bridge.swift` connects them to the private module, `Streams.swift` has what a manager
  asked for, and `Platform.swift` runs the sensors of the platform library's input extension.

`CMMotionManager`, `CMAltimeter` and other classes that the headers keep from Mac programs are in the Mac's library too, as in the
system's.

## Behavior

- Device motion takes an accelerometer. Without a gyroscope the attitude follows the accelerometer alone, and there is no rotation rate.
- The gyroscope says how the device turns, the accelerometer slowly corrects which way is down, and in the frames that ask for it the
  magnetometer corrects where north is.
- A sensor runs as often as the program's manager that wants the most readings asked for, and only while one needs it.
- Relative altitude is worked out from the change in pressure.
- The data classes read and write the system's archives.
- The platform library is called on the main thread, whose run loop has to run. The first question for a sensor waits for it.

## Not implemented

- True north, which takes the device's place, and the accuracy of a heading, which is always -1.
- Steps, kinds of motion, recordings, batches, absolute altitude and headphones: these say that they aren't available, and queries
  have an error.
- `showsDeviceMovementDisplay` and `deviceMotionBody` are only kept.
- The platform library has one handler for its input. In a program that uses both CoreMotion and GameController, only the one that
  started last gets readings.
- Archives leave out the values that no public property has.
- The classes that only watches have, exports that no public header declares, and any Swift interface.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreMotion
swift test --filter CoreMotionPrivateTests
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh CoreMotion .build/scaffolds/CoreMotion
Scripts/check-scaffold.py CoreMotion
```
