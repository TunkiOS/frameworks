# IOKit

An implementation of [IOKit](https://developer.apple.com/documentation/iokit): what a program asks of the machine's devices, of its power
and of its input devices. It exports the public C interface of the system's library for 64-bit macOS. It is not built for Mac Catalyst or
iOS.

## What works

- **The registry**: matching dictionaries, services, iterators, properties, paths and planes. It holds the machine itself, with its model
  and identifier, the root of the power management, and the network adapters. The platform's gamepads and battery come and go in it.
- **Notifications** of services that come and go, and of what happens to one, on a run loop or a queue.
- **Input devices**: managers, devices, elements with their calibration, values, reports, queues and transactions, and the older interface
  through plug-ins. The devices are the platform's gamepads, each as a common wired controller with 15 buttons, two sticks and two
  triggers.
- **Power**: assertions, which keep the platform from sleeping, the battery among the power sources, and calls before sleep and after waking.

The rules are in the module `IOKitPrivate`, which needs no Apple framework. The sources here give them the C interface. The platform
library gives the gamepads, the battery and sleep; without it there are none.

## What is different

- There is no kernel behind the library, so no other service exists: no disks, USB devices, displays, keyboards or mice. A search for them
  finds nothing, as on a machine without them. `IOServiceOpen` always fails, and the only connection is that of `IOPMFindPowerManagement`.
- `IOPlatformSerialNumber` is not the machine's serial number but twelve characters of its identifier.
- Every network adapter counts as built in, and hangs on an Ethernet controller.
- No input device takes values or reports, so that gamepads can't rumble through it.
- A program can't put the machine to sleep, wake it at a time, or change how it saves power. `IOPMSleepEnabled` is false.
- Only the program's own assertions are known.
- There are no Mach messages: a program that receives on a notification port itself hears nothing. It has to use the run loop source or a queue.
- The remaining placeholders stop the program: the event system and its parameters (`NX…`, `IOHIDGet…`, `IOHIDSet…`), virtual input
  devices, displays and I2C, network statistics, shared data queues, `IOCFSerialize` and its like, and `IOCatalogue…`.

## What the headers leave out

- Inline functions, which compile into the program: `CDConvertLBAToMSF`, `CDConvertMSFToClippedLBA`, `CDConvertMSFToLBA`, `CDConvertTrackNumberToMSF`, `CDTOCGetDescriptorCount`, `IOVirtualRangeMake`.
- Function-like macros: `BIT`, `BitRange`, `BitRangePhase`, `CHAN_BIT`, `CHAN_MASK`, `CSRBitRange`, `CSRBitRangePhase`, `CSR_BIT`, `CalculateIOVideoDeviceNotificationMessageSize`, `EV_SCALE_BRIGHTNESS`, `EncodeRequest`, `EventCodeMask` and 42 more.
- Declarations the SDK's stub does not export are declared only: `AppleConvergedIPCControlUserClientCommands`, `AppleConvergedIPCLoggerKnobInterfaceFlavors`, `AppleConvergedIPCLoggerKnobSubsystems`, `AppleConvergedIPCUserClientCommands`, `IORPCMessageFromMach`, `IOURLWriteDataAndPropertiesToResource`.
- Exports that no public header declares, and any Swift interface.

## Tests

`Private/Tests` tests the rules, and `Tests/main.m` the public interface. The latter holds for the system's framework too, but for the
part that needs the platform library of the tests:

```sh
swift test --filter IOKitPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh IOKit
clang -fobjc-arc Frameworks/IOKit/Tests/main.m -framework IOKit -framework Foundation -o .build/iokit-tests
Scripts/check-scaffold.py IOKit
```
