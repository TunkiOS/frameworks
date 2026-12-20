# CoreBluetooth

Bluetooth Low Energy as a central (`CBCentralManager`, `CBPeripheral`,
`CBService`, `CBCharacteristic`, `CBDescriptor`) and as a peripheral
(`CBPeripheralManager`, `CBMutableService`, `CBMutableCharacteristic`,
`CBATTRequest`, `CBCentral`), with `CBUUID`, `CBError` and `CBATTError`.

Unlike the overlays here, this module is a whole framework:

- `include/CoreBluetooth/` holds its Objective-C headers, written for this
  project from the framework's documented behavior and the names programs
  built against the SDK already contain.
- `Sources/` implements them in Swift, with `@objc @implementation`
  extensions of the header-declared classes. `Constants.m` defines the
  string constants and error domains, which Swift cannot define as C globals.
- Everything that touches a radio goes through the platform layer's
  Bluetooth extension (`org.tunki.bluetooth`, `TKPBluetooth.h`), a table of
  C functions: `Platform.swift` opens the platform library, drives its event
  loop and routes its events to the managers. The library is the one named by
  `TKP_PLATFORM_LIBRARY`, or `libTunkiPlatform.dylib` (`.so`) otherwise; a
  platform without the extension makes every manager report
  `CBManagerStateUnsupported`.

## Building and testing

    Scripts/build-framework.sh CoreBluetooth <output directory>
    Scripts/test-corebluetooth.sh

The first writes `CoreBluetooth.framework` (install name
`/System/Library/Frameworks/CoreBluetooth.framework/Versions/A/CoreBluetooth`,
with its headers, module map and Swift module). The second builds a copy
that loads beside the system's own, a mock platform library that plays a
radio with one remote peripheral and a remote central, and a test program
that runs against them. It builds for `arm64` and `x86_64` macOS and for
iOS and the iOS simulator.

## Behavior

- Delegate calls run on the queue given at creation, the main queue when
  nil. Calls into the platform and its events all run on one queue of the
  framework's own; a remote read or write of a published characteristic
  waits up to three seconds for the delegate to answer it.
- A peripheral's `identifier` is the device's UUID when the platform names
  it with one, else a UUID derived from the platform's name for it, the same
  every time.
- A characteristic with a fixed `value` is read without asking the delegate.

## What the platform layer does not offer yet

These report `CBErrorOperationNotSupported` to the delegate:

- descriptors (discovery, reading and writing), included services and RSSI
  reads of a connection;
- L2CAP channels (`openL2CAPChannel:`, `publishL2CAPChannel...`);
- connection events, state restoration and the ANCS options, which are
  accepted and ignored.

Also limited by the platform's table: a read of a published characteristic
has no offset, `updateValue:...onSubscribedCentrals:` reaches every
subscribed central, a central's `maximumUpdateValueLength` is 20, and the
advertisement carries only the local name and service UUIDs.

## Sources

Apple's public documentation for behavior, and the SDK's headers for the
names of symbols, which `nm` on the framework was compared with. No other
source was used, and no Apple source code.

## Portable Swift module

The new CoreBluetoothPrivate module contains Bluetooth UUID encoding, shortening and expansion, along with stable device identifier mapping. Other Bluetooth state and platform operations still need extraction.
