# MobileDevice

The system framework that programs use to find iPhones, iPads and iPod
touches attached over USB or the network, to pair with them, to read their
values, to start their services and to talk to those. It is a private
framework with no public documentation, so only the part that programs are
known to call is provided (see Included and Uncertain).

Like MobileWiFi, this module is a whole framework:

- `include/MobileDevice/` holds the C headers, written for this project.
- `Sources/` implements them in Swift. Each function is exported with
  `@c(<name>)`; the objects behind the references (`AMDeviceRef`,
  `AMDServiceConnectionRef`, `AFCConnectionRef`, and so on) are Swift classes,
  so `CFRetain` and `CFRelease` work on them. A reference that a program hands
  back is checked against the live objects before it is used, so a stale or
  invented one gets an error and not a crash. Arguments of Core Foundation
  class type are taken as raw pointers in Swift, because `@c` cannot carry
  those types; the C signature is the header's.
- `Private/` (MobileDevicePrivate) holds the logic that needs no device and no
  library: error numbers and how libimobiledevice's statuses map to them, the
  AFC packet layout, the notification proxy's framing, and the event and
  application-list conversions. It has Swift Testing tests.

## What it needs

Devices are found and reached through the system's usbmuxd, by way of
libimobiledevice (with libplist). A system image has to provide both the
library and a running usbmuxd daemon: they are not part of this repository,
and upstream PureDarwin ships neither libimobiledevice, libusbmuxd nor
usbmuxd (the upstream usbmuxd is libusb based). Where either is missing the
framework still loads, and every call that needs a device fails: subscribing
reports `kAMDMuxError`, and the calls on a device reference report
`kAMDInvalidArgumentError` or `kAMDNotConnectedError`.

### Linking the library

`CLibimobiledevice` (`Frameworks/MobileDevice/CLibimobiledevice`) is a system
library target: a module map and a shim header over the headers of
libimobiledevice and libplist, found with pkg-config (`libimobiledevice-1.0`,
which requires libplist and libusbmuxd). Homebrew's `libimobiledevice` and
Debian's `libimobiledevice-dev` provide it.

The framework links it only where it can:

- `Scripts/build-framework.sh` reads `Frameworks/MobileDevice/SystemLibraries`.
  When pkg-config finds every library listed and the target is macOS, the
  headers go on the compiler's path, the libraries are linked, and the
  framework is marked as not for the dyld shared cache (the libraries are not
  in it). `SYSTEM_LIBRARIES=0` forces the other way.
- `Package.swift` declares the system library target, and makes the framework
  depend on it, only when the headers are installed in a usual prefix.
  `swift build` on a machine without them is unaffected.
- Otherwise `LoadedBackend` opens the libraries when the first call needs
  them (the names `libimobiledevice-1.0.6.dylib` and `libplist-2.0.4.dylib` or
  their `.so` equivalents, in the usual folders), so a machine without them
  only loses its devices. `MOBILEDEVICE_IMOBILEDEVICE_LIBRARY` and
  `MOBILEDEVICE_PLIST_LIBRARY` name other libraries to open; the tests use them
  to substitute a mock.

The two ways are one `Backend` protocol with two implementations, so the
framework's behavior does not depend on which it was built with. As with
CSystemZlib in the Swift packages, the system library is a build-time
dependency of the image's framework and the library it links must be on the
image.

## Building and testing

    Scripts/build-framework.sh MobileDevice <output directory>
    Scripts/test-mobiledevice.sh
    swift test --filter MobileDevicePrivateTests

The framework is installed as
`/System/Library/PrivateFrameworks/MobileDevice.framework/MobileDevice` in CI
(`INSTALL_NAME`). The test script builds a copy that loads from the build
folder without linking the libraries, a mock libimobiledevice and libplist
(one device, a file service and a notification proxy), and a C test program;
it runs once with the mock and once with no library at all.

## Behavior

- Notifications are delivered on the run loop of the thread that subscribed,
  first for the devices already attached. The device reference in a callback
  is owned by the framework and valid until the disconnect callback returns.
- `AMDeviceConnect` opens the device (USB, or the network for a device that
  came from a network event) and a lockdown client. `AMDeviceStartSession`
  runs libimobiledevice's handshake, which checks the pairing and starts the
  session; services need one.
- Values cross to and from libimobiledevice as XML property lists.
- A service connection can be used with `AMDServiceConnectionSend` and
  `...Receive` (receive waits up to 30 seconds), or by `...GetSocket`, which
  returns one end of a socket pair that two framework threads join to the
  service, for AFC.
- AFC operations are carried out one at a time, in the order submitted.
  `AFCConnectionProcessOperation` waits for the result;
  `AFCConnectionSubmitOperation` does it on a thread and reports to the
  callback on the scheduled run loop (or, with none, on that thread). A
  status reply with a nonzero device status becomes `0xE8004000 | status`;
  a request that cannot be sent or whose reply cannot be read, `0xE800400B`.
- The notification proxy listener reads on a thread of the framework and calls
  back there.

## Included

`AMDeviceNotificationSubscribe`, `...Unsubscribe`; `AMDeviceConnect`,
`...Disconnect`, `...IsValid`, `...ValidatePairing`, `...PairWithOptions`,
`...Unpair`, `...StartSession`, `...StopSession`, `...CopyDeviceIdentifier`,
`...GetConnectionID`, `...GetInterfaceType`, `...USBLocationID`,
`...CopyValue`, `...CopyValueWithError`, `...SetValue`, `...RemoveValue`,
`...LookupApplications`, `...SecureStartService`; `AMDCopyErrorText`;
`AMDServiceConnectionSend`, `...Receive`, `...Invalidate`, `...GetSocket`,
`...GetSecureIOContext`; `AMDSecureListenForNotifications`,
`...ObserveNotification`, `...PostNotification`; `AMDevicePowerAssertionCreate`,
`AMDeviceGetWirelessBuddyFlags`, `AMDeviceCreateWakeupToken` (always fails);
`AMSIsSyncServicesEnabled`, `AMSGetDataClassInfoForTarget`,
`AMSCopySourcesForRestoreCompatibleWith`; and the AFC connection, operation
and file descriptor calls declared in `AFC.h`.

About a hundred more calls (activation, application install and archive,
recovery, DFU and restore modes, the rest of the sync service, the wakeup
operation) are exported so that programs that look them up by name find them,
but they take six words, do nothing, and return a failure (or null); they have
no declarations. `AMDeviceSecureCheckCapabilitiesMatch` reports that every
capability matches.

## Uncertain

There is no public documentation for this framework and no public header. The
signatures, constants and behavior come from how client programs are known to
call these functions, not from a specification:

- The error numbers (`kAMD...Error`) and which of them each lower-level error
  becomes. Only the ones listed in `AMDevice.h` exist.
- The notification callback structure and the message numbers (only connected
  and disconnected are used), and the two ignored integers of
  `AMDeviceNotificationSubscribe`.
- The `flags` of `AFCConnectionCreate`, its `context` (kept, never passed), the
  callback's `code` (always 1) and which thread it runs on without a run loop.
- The lock kinds sent by the AFC lock operation (6 to lock, 5 to unlock), and
  the exact reading of the open-file mode (1 read, 2 write).
- Whether `libimobiledevice`'s `lockdownd_set_value` takes ownership of the node
  (it is not freed here, which leaks at worst).
- The power assertion, wake-up token and wireless flag calls are placeholders.
- The `reserved` arguments of the notification proxy calls, and what the
  secure I/O context of a connection should be.
- `AMDeviceLookupApplications` returns a dictionary by bundle identifier; the
  options are passed to installation_proxy as its query.
- Network devices: the framework passes the network lookup flag for devices
  reported over the network, without testing it.
- Anything not listed under Included.
