# IOBluetooth

The public C and Objective-C interface of IOBluetooth for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 27 headers, with the declarations the SDK fixes.
- Placeholders for 18 classes and 64 functions (`Sources/Placeholders.m`).
- 61 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).
- It re-exports CoreBluetooth, as the system's does.

## What is not

- Function-like macros: `BluetoothCoDMinorPeripheral1`, `BluetoothCoDMinorPeripheral2`, `BluetoothGetDeviceClassMajor`, `BluetoothGetDeviceClassMinor`, `BluetoothGetSecondsFromSlots`, `BluetoothGetServiceClassMajor`, `BluetoothGetSlotsFromSeconds`, `BluetoothHCIExtractCommandOpCodeCommand`, `BluetoothHCIExtractCommandOpCodeGroup`, `BluetoothHCIMakeCommandOpCode`, `BluetoothHCIMakeCommandOpCodeEndianSwap`, `BluetoothHCIMakeCommandOpCodeHostOrder` and 15 more.
- Methods declared on other frameworks' classes that the system's classes do not have, since programs implement them, are declared only: `+[NSObject withL2CAPChannelRef:]`, `-[NSObject fileTransferServicesAbortComplete:error:]`, `-[NSObject fileTransferServicesConnectionComplete:error:]`, `-[NSObject fileTransferServicesCopyRemoteFileComplete:error:]`, `-[NSObject fileTransferServicesCopyRemoteFileProgress:transferProgress:]`, `-[NSObject fileTransferServicesCreateFolderComplete:error:folder:]`, `-[NSObject fileTransferServicesDisconnectionComplete:error:]`, `-[NSObject fileTransferServicesFilePreparationComplete:error:]`, `-[NSObject fileTransferServicesPathChangeComplete:error:finalPath:]`, `-[NSObject fileTransferServicesRemoveItemComplete:error:removedItem:]`, `-[NSObject fileTransferServicesRetrieveFolderListingComplete:error:listing:]`, `-[NSObject fileTransferServicesSendFileComplete:error:]` and 6 more.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh IOBluetooth .build/scaffolds/IOBluetooth
Scripts/check-scaffold.py IOBluetooth
```
