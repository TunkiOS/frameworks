# IOBluetooth

A clean-room implementation of the IOBluetooth framework for 64-bit macOS: classic Bluetooth's controller, devices,
inquiries, pairing, the descriptions of services, and RFCOMM and L2CAP channels. The headers are in
`include/IOBluetooth`. It re-exports CoreBluetooth, as the system's does.

## IOBluetoothPrivate

The logic is in `Private`, a Swift module that builds on Linux too: addresses, identifiers, data elements and service
records with their bytes, inquiries, pairing, channels, published services, and `ClassicRadio`, the protocol for the part
of the system that has the controller.

`Sources/Bridge.swift` gives it to the classes, which are in Objective-C: their factory methods and instance variables
are declared in ways that Swift can't implement.

## The controller

`Sources/Platform.swift` is a `ClassicRadio` over the platform layer: the `classic` table of its Bluetooth extension, in
the library that `TKP_PLATFORM_LIBRARY` names. Without that table, as in an older library or on a platform where classic
Bluetooth isn't written yet, the framework is as on a computer without Bluetooth: there is no default controller, no device
is paired, connections and inquiries fail with `kIOReturnNoDevice`, and channels and pairing with `kIOReturnUnsupported`.

The library is called on a queue of its own, so a call that waits may be made on the main thread. Delegates, targets and
notifications are called on the main run loop. CoreBluetooth asks the same library for events on another queue, though the
layer wants one; a loop that all frameworks share would be the remedy.

What a device needs of the user while it is paired is asked of `IOBluetoothDevicePair`'s delegate, and is refused if that
has no method for it. A device that has nothing to compare is accepted, as the program asked for that device. Devices
that begin to pair by themselves are refused.

## What is here

- Addresses, service identifiers, data elements, attributes and records, with their archives.
- Devices by their address, and what a controller knows of them; connections, and notifications of them.
- Pairing with a code, a number to compare, or a number to type.
- Records of a device's services, and services of this computer. If a channel or port is in use, another is assigned, and
  the record that is returned has it.
- Channels, opened from here or by a device. A computer listens for a number while a record that names it is published, or
  while a notification for incoming channels of that number is registered.
- The controller's power functions that the library exports and the headers don't declare.

Apple's documentation doesn't say these, and they are choices made here:

- A call that waits for a channel to open doesn't tell the delegate that it has opened.
- A channel that is closed from here tells its delegate and its notifications, as one that the device closes does.
- L2CAP channels are given retained, as is documented for RFCOMM's.
- Connections and channels that are there already aren't told of when a notification is registered.

## What is not

- Echo requests, the supervision timeout, serial line settings, favorites and recent devices, asking for another L2CAP
  packet size, and an L2CAP channel's two identifiers. The platform layer has none of these.
- Names aren't asked for: `remoteNameRequest:` succeeds with what is known, and an inquiry tells only the names that come
  with its answers.
- Published services end with the program: `Persistent` and `TargetApplication` are not used.
- The older ways to hear of data that the headers declare on `NSObject`.
- OBEX, hands-free devices and gateways, and `IOBluetoothPackData` and its like are placeholders that stop the program
  (`Sources/Placeholders.m`).
- An archived device is only read by this framework.
- Function-like macros: `BluetoothCoDMinorPeripheral1`, `BluetoothCoDMinorPeripheral2`, `BluetoothGetDeviceClassMajor`, `BluetoothGetDeviceClassMinor`, `BluetoothGetSecondsFromSlots`, `BluetoothGetServiceClassMajor`, `BluetoothGetSlotsFromSeconds`, `BluetoothHCIExtractCommandOpCodeCommand`, `BluetoothHCIExtractCommandOpCodeGroup`, `BluetoothHCIMakeCommandOpCode`, `BluetoothHCIMakeCommandOpCodeEndianSwap`, `BluetoothHCIMakeCommandOpCodeHostOrder` and 15 more.
- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `+[NSObject withL2CAPChannelRef:]`, `-[NSObject fileTransferServicesAbortComplete:error:]`, `-[NSObject fileTransferServicesConnectionComplete:error:]`, `-[NSObject fileTransferServicesCopyRemoteFileComplete:error:]`, `-[NSObject fileTransferServicesCopyRemoteFileProgress:transferProgress:]`, `-[NSObject fileTransferServicesCreateFolderComplete:error:folder:]`, `-[NSObject fileTransferServicesDisconnectionComplete:error:]`, `-[NSObject fileTransferServicesFilePreparationComplete:error:]`, `-[NSObject fileTransferServicesPathChangeComplete:error:finalPath:]`, `-[NSObject fileTransferServicesRemoveItemComplete:error:removedItem:]`, `-[NSObject fileTransferServicesRetrieveFolderListingComplete:error:listing:]`, `-[NSObject fileTransferServicesSendFileComplete:error:]` and 6 more.
- Exports that no public header declares, and any Swift interface.

## Checking

The platform layer's headers are found in `../tunki-platform/include` or `$TKP_INCLUDE`. `Tests/MockPlatform.c` is a library
with a scripted controller; no test uses this computer's Bluetooth, and none has been run with a real one.

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh IOBluetooth .build/scaffolds/IOBluetooth
swift test --filter IOBluetoothPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh IOBluetooth
Scripts/check-scaffold.py IOBluetooth
```
