# CoreAudio

An implementation of [Core Audio](https://developer.apple.com/documentation/coreaudio)'s hardware layer: the devices that play and record, and
the host's clock. It exports the public C and Objective-C interface of the system's library for 64-bit macOS, and is built for Mac Catalyst and
iOS too.

## What works

- **Audio objects**: the system object, a device for playing, one for recording if the platform has one, their streams, and this process. Their
  properties are read, set and listened to with the functions of objects, and with the older ones of the hardware, devices and streams.
- **Cycles**: functions and blocks that a device calls for its samples, any number of them for one device. What they play is added up.
- **Settings of a device**: the sample rate, the format and the frames of a cycle, also while it runs, and having the device to oneself.
- **Time**: the time of a device, translations between samples and the host's clock, and starting at a time.
- **`CATapDescription`**, all of it.

The devices are those of the platform layer's audio extension (`TKPAudio.h`), from the library that `TKP_PLATFORM_LIBRARY` names or
`libTunkiPlatform.dylib`. Without one there is still a device for playing. It calls for samples at its pace and nobody hears them, so that a
program that waits for its sound to be played goes on.

The properties, the listeners, and the reckoning of time and of cycles are in the module `CoreAudioPrivate`, which needs no Apple framework.

## What is different

- There are no aggregate devices and no process taps: making one gives `kAudioHardwareUnsupportedOperationError`.
- There are no plug-ins, transport managers, boxes, clocks or controls. A device has no volume and can't be muted.
- Devices are not seen to come and go: they are those that were there at the first call.
- The default devices can only be set to what they are.
- Some properties of the system's devices are missing: `kAudioDevicePropertyIOProcStreamUsage`, `kAudioDevicePropertyIOThreadOSWorkgroup`,
  `kAudioDevicePropertyClockDevice`, `kAudioDevicePropertyIcon`, `kAudioDevicePropertyProcessMute` and those of voice activity.
- Having a device to oneself keeps no other process from it.
- The latency of a device is always zero.
- The platform library is called on the main thread. If that is busy for more than a second at the first call, a device for playing with two
  channels at 48000 Hz is assumed, and none for recording.

## What the headers leave out

- Exports that no public header declares, and any Swift interface.

## Tests

`Private/Tests` tests the properties, listeners, time and cycles, and `Tests/main.m` the public interface. The latter holds for the system's
library too, but for the checks that start a device: they run over the platform library in `Tests/MockPlatform.c`.

```sh
swift test --filter CoreAudioPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreAudio
clang -fobjc-arc Frameworks/CoreAudio/Tests/main.m -framework CoreAudio -framework Foundation -framework IOKit -o .build/core-audio-tests
Scripts/check-scaffold.py CoreAudio
```
