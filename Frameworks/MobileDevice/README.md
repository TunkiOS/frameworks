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
- `Private/` (MobileDevicePrivate) holds the Swift wrapper over
  libimobiledevice and libplist (`IDevice`, `LockdownClient`, `ServiceClient`,
  `InstallationProxy`, `PropertyListNode` and the device events), which owns
  the library's handles and frees them, and turns its statuses into
  MobileDevice error numbers (`MobileDeviceError`). It also holds the logic
  that needs no device: the error numbers, the AFC packet layout, the
  notification proxy's framing, the event and application-list conversions,
  and the device-link protocol and mobilebackup2 backup (`DeviceLink`,
  `MobileBackup`). It has Swift Testing tests. The framework's `Sources`
  call libimobiledevice only through this wrapper.

## What it needs

Devices are found and reached through the system's usbmuxd, by way of
libimobiledevice (with libplist and libusbmuxd), which every platform that
builds or runs MobileDevice must have. A system image has to provide the
libraries and a running usbmuxd daemon: they are not part of this repository,
and upstream PureDarwin ships neither libimobiledevice, libusbmuxd nor
usbmuxd (the upstream usbmuxd is libusb based). With the libraries and no
usbmuxd, subscribing reports `kAMDMuxError` and the calls on a device
reference report `kAMDInvalidArgumentError` or `kAMDNotConnectedError`.

### Linking the library

`CLibimobiledevice` (`Frameworks/MobileDevice/CLibimobiledevice`) is a system
library target: a module map and a shim header over the headers of
libimobiledevice and libplist, found with pkg-config (`libimobiledevice-1.0`,
which requires libplist and libusbmuxd). Homebrew's `libimobiledevice` and
Debian's `libimobiledevice-dev` provide it. Only MobileDevicePrivate imports
it (`internal import`), and only MobileDevicePrivate links the libraries.

- `Package.swift` declares the system library target on every platform and
  makes MobileDevicePrivate depend on it. Builds for iOS and Catalyst
  destinations leave MobileDevice out (`FRAMEWORKS_WITHOUT_MOBILEDEVICE`), as
  the libraries are the Mac's.
- `Scripts/build-implemented-framework.sh` reads
  `Frameworks/MobileDevice/Private/SystemLibraries`: pkg-config must find each
  library listed; its module map and headers go on the compiler's path, the
  library is linked, and the framework is marked as not for the dyld shared
  cache (the libraries are not in it). `Scripts/build-framework.sh` builds
  MobileDevicePrivate first and marks MobileDevice the same way.
- Homebrew on an arm64 Mac has the libraries for arm64 only. For an x86_64
  framework, `Scripts/library-stubs.sh x86_64 <dir> libimobiledevice-1.0
  libplist-2.0` makes link stubs of them, and `PKG_CONFIG_PATH=<dir>/pkgconfig`
  points the build at the stubs, as CI does.

As with CSystemZlib in the Swift packages, the libraries are a build-time
dependency of the image's framework, and the libraries it links (by
Homebrew's install names) must be on the image.

## Building and testing

    Scripts/build-framework.sh MobileDevice <output directory>
    Scripts/test-mobiledevice.sh
    swift test --filter MobileDevicePrivateTests

The framework is installed as
`/System/Library/PrivateFrameworks/MobileDevice.framework/MobileDevice` in CI
(`INSTALL_NAME`), for macOS only. The test script builds a copy that loads
from the build folder, a mock libimobiledevice and libplist (one device, a
file service, a notification proxy and an installation proxy) under the file
names and install names of the libraries MobileDevicePrivate links, and a C
test program, and runs it with `DYLD_LIBRARY_PATH` set so that the mock is
loaded in their place. There is no longer a run without the library: the
framework cannot load without it. The Swift tests run the wrapper against the
real libplist (and libimobiledevice, for a device that is not attached), and
the backup against a scripted device.

## Behavior

- Notifications are delivered on the run loop of the thread that subscribed,
  first for the devices already attached. The device reference in a callback
  is owned by the framework and valid until the disconnect callback returns.
- `AMDeviceConnect` opens the device (USB, or the network for a device that
  came from a network event) and a lockdown client. `AMDeviceStartSession`
  runs libimobiledevice's handshake, which checks the pairing and starts the
  session; services need one.
- Values cross between Foundation and libplist as XML property lists.
- A service connection can be used with `AMDServiceConnectionSend` and
  `...Receive` (receive waits up to 30 seconds), or by `...GetSocket`, which
  returns one end of a socket pair that two framework threads join to the
  service, for AFC.
- AFC operations are carried out one at a time, in the order submitted. When
  an operation fails because its descriptor was closed (the device closes the
  service when a sync ends, while the program still holds the connection),
  the service it came from is started again, with a session if the device has
  none, and the operation is tried once more on the new descriptor.
  `AFCConnectionProcessOperation` waits for the result;
  `AFCConnectionSubmitOperation` does it on a thread and reports to the
  callback on the scheduled run loop (or, with none, on that thread). A
  status reply with a nonzero device status becomes `0xE8004000 | status`;
  a request that cannot be sent or whose reply cannot be read, `0xE800400B`.
- The notification proxy listener reads on a thread of the framework and calls
  back there.
- `AMSBackupWithOptions` backs a device up over com.apple.mobilebackup2 into
  `~/Library/Application Support/MobileSync/Backup/<udid>`, with the
  Info.plist, Status.plist and Manifest.plist that iTunes lists a backup by.
  The device drives it with device-link messages: this side sends the files
  it asks for, stores the files it sends, and makes, moves, copies and removes
  what it names under the backup folder (a path with `..` is refused). It
  reports progress to the callback as the device reports it, and starts a
  session if the device has none, leaving it open.
- `AMSIsSyncServicesEnabled` says sync services are on, and
  `AMSCopySourcesForRestoreCompatibleWith` lists the Info.plist of each
  backup in that folder.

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
`AMSCopySourcesForRestoreCompatibleWith`, `AMSBackupWithOptions`; and the AFC
connection, operation and file descriptor calls declared in `AFC.h`.

About a hundred more calls (activation, application install and archive,
recovery, DFU and restore modes, the rest of the sync service, the wakeup
operation) are exported so that programs that look them up by name find them,
but they take six words, do nothing, and return a failure (or null); they have
no declarations. `AMDeviceSecureCheckCapabilitiesMatch` reports that every
capability matches: its fifth argument receives a dictionary with
`CapabilitiesMatch` true and `AppBlacklisted` false.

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
- `AMSBackupWithOptions`: what its first argument is (it is only passed back
  to the progress callback), whether the second is always the device's
  identifier, what the options hold, and its return values beyond 0 for a
  whole backup.
- The `iTunes Version` written in a backup's Info.plist, and the backup
  status `Version`.
- Network devices: the framework passes the network lookup flag for devices
  reported over the network, without testing it.
- Anything not listed under Included.
