# IOBluetooth

A clean-room implementation of the IOBluetooth framework for 64-bit macOS: classic Bluetooth's controller, devices,
inquiries, and the descriptions of services. The headers are in `include/IOBluetooth`. It re-exports CoreBluetooth, as
the system's does.

## IOBluetoothPrivate

The logic is in `Private`, a Swift module that builds on Linux too: addresses, identifiers, data elements, service
records, inquiries, and `ClassicRadio`, the protocol for the part of the system that has the controller.

`Sources/Bridge.swift` gives it to the classes, which are in Objective-C: their factory methods and instance variables
are declared in ways that Swift can't implement.

**There is no controller yet.** The platform layer's Bluetooth extension is for Low Energy only, so `Bridge.swift` uses
`NoRadio`, and the framework is as on a computer without Bluetooth: there is no default controller, no device is paired,
and connections and inquiries fail with `kIOReturnNoDevice`. An extension for classic Bluetooth would be adapted to
`ClassicRadio` there, and the rest is written for it.

## What is here

- Addresses, service identifiers, data elements, attributes and records, with their archives.
- Devices by their address, and what a controller would know of them.
- The controller's power functions that the library exports and the headers don't declare.

## What is not

- Channels can't be opened, and pairing can't begin: these give `kIOReturnUnsupported`.
- OBEX, hands-free devices and gateways, and `IOBluetoothPackData` and its like are placeholders that stop the program
  (`Sources/Placeholders.m`).
- Notifications of connections and channels are never sent.
- An archived device is only read by this framework.
- Function-like macros: `BluetoothCoDMinorPeripheral1`, `BluetoothCoDMinorPeripheral2`, `BluetoothGetDeviceClassMajor`, `BluetoothGetDeviceClassMinor`, `BluetoothGetSecondsFromSlots`, `BluetoothGetServiceClassMajor`, `BluetoothGetSlotsFromSeconds`, `BluetoothHCIExtractCommandOpCodeCommand`, `BluetoothHCIExtractCommandOpCodeGroup`, `BluetoothHCIMakeCommandOpCode`, `BluetoothHCIMakeCommandOpCodeEndianSwap`, `BluetoothHCIMakeCommandOpCodeHostOrder` and 15 more.
- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `+[NSObject withL2CAPChannelRef:]`, `-[NSObject fileTransferServicesAbortComplete:error:]`, `-[NSObject fileTransferServicesConnectionComplete:error:]`, `-[NSObject fileTransferServicesCopyRemoteFileComplete:error:]`, `-[NSObject fileTransferServicesCopyRemoteFileProgress:transferProgress:]`, `-[NSObject fileTransferServicesCreateFolderComplete:error:folder:]`, `-[NSObject fileTransferServicesDisconnectionComplete:error:]`, `-[NSObject fileTransferServicesFilePreparationComplete:error:]`, `-[NSObject fileTransferServicesPathChangeComplete:error:finalPath:]`, `-[NSObject fileTransferServicesRemoveItemComplete:error:removedItem:]`, `-[NSObject fileTransferServicesRetrieveFolderListingComplete:error:listing:]`, `-[NSObject fileTransferServicesSendFileComplete:error:]` and 6 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh IOBluetooth .build/scaffolds/IOBluetooth
swift test --filter IOBluetoothPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh IOBluetooth
Scripts/check-scaffold.py IOBluetooth
```
