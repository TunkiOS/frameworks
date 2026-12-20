# MobileWiFi

A CoreFoundation-style client for Wi-Fi devices: a manager
(`WiFiManagerClientRef`) that owns the devices, a device
(`WiFiDeviceClientRef`) for each Wi-Fi interface, and networks
(`WiFiNetworkRef`) that carry a record, an in-memory password and two dates.
It is a system framework with no public documentation, so only the part
that programs are known to call is provided (see Included and Uncertain).

Like CoreBluetooth, this module is a whole framework:

- `include/MobileWiFi/` holds the C headers, written for this project.
- `Sources/` implements them in Swift. Each function is exported with
  `@c(<name>)`; the objects behind the references are Swift classes (so
  `CFRetain` and `CFRelease` work on them, and they go in `CFArray`s).
  Arguments of CoreFoundation class type are taken as raw pointers in Swift,
  because `@c` cannot carry those types; the C signature is the header's.
- Everything that touches a radio goes through the platform layer's Wi-Fi
  extension (`org.tunki.wifi`, `TKPWiFi.h`). `Platform.swift` opens the
  platform library named by `TKP_PLATFORM_LIBRARY` (or `libTunkiPlatform`),
  drives its event loop while a request is outstanding, and routes results
  to the device that asked. A platform without the extension makes
  `WiFiManagerClientCreate` return null.

## Building and testing

    Scripts/build-framework.sh MobileWiFi <output directory>
    Scripts/test-mobilewifi.sh

The framework is installed as
`/System/Library/PrivateFrameworks/MobileWiFi.framework/MobileWiFi` in CI
(`INSTALL_NAME`). The test script builds a copy that loads from the build
folder, a mock platform library with one interface, `wlan0`, and four access
points, and a C-level test program; it runs once with Wi-Fi and once with a
platform that has none.

## Behavior

- Callbacks run on the first run loop the manager was scheduled on. A scan
  on an unscheduled manager is refused (error 22), as is a join with a
  callback.
- A device runs one scan and one join at a time (error 16 if busy). A
  cancelled scan does not call back.
- Errors are system error numbers: 12, 16, 22, 45 (platform: unsupported)
  and 50 (platform: unavailable, which is what a failed join reports).
- A network's password lives only in the object. `WiFiManagerClientCopyNetworks`
  returns an empty array: the platform layer has no saved-network store.
- A record made from a scan has `SSID_STR`, `SSID`, `BSSID`, `CHANNEL`,
  `RSSI`, `AP_MODE` (always 2), `CAPABILITIES` (`0x01`, plus `0x10` for any
  protected network) and, by security type, `RSN_IE` (WPA2, WPA3,
  enterprise; group and pairwise cipher 4, key management 2, 8 or 1, the
  802.11 suite selector numbers) or `WPA_IE` (cipher 2, key management 2).
- Scan options: `SSID_STR` filters by name, `SCAN_MERGE` keeps the
  strongest entry for each name, `SCAN_PHY_MODE` is ignored.

## Included

`WiFiManagerClientCreate`, `...ScheduleWithRunLoop`, `...UnscheduleFromRunLoop`,
`...CopyDevices`, `...CopyNetworks`, `...SetPower`;
`WiFiDeviceClientGetInterfaceName`, `...GetPower`, `...CopyCurrentNetwork`,
`...ScanAsync`, `...ScanCancel`, `...AssociateAsync`;
`WiFiNetworkCreate`, `...CopyRecord`, `...GetSSID`, `...RequiresPassword`,
`...CopyPassword`, `...SetPassword`, `...RemovePassword`,
`...GetAssociationDate`, `...SetAssociationDate`.

## Uncertain

There is no public documentation for this framework and no public header.
The signatures and the behavior below come from how client programs are
known to call these functions, not from a specification:

- The `flags` argument of `WiFiManagerClientCreate` (accepted, ignored).
- The callback types: the scan callback's argument order, and the join
  callback entirely (its arguments and whether it is optional).
- Association date kinds 0 and 1: what the second one means.
- The record keys and values: `AP_MODE`, the cipher and key-management
  numbers, and which keys a real record has beyond those listed.
- The meaning of `SCAN_MERGE` and `SCAN_PHY_MODE`.
- Error numbers, and whether a scan on an unscheduled manager is refused.
- Whether `WiFiManagerClientSetPower` acts on all devices, and its result.
- Anything not listed under Included: the rest of the framework (saved
  network management, auto-join, link events, hotspot, notifications) is not
  implemented.

## Platform gaps

`TKPWiFi.h` has no saved-network store (so `CopyNetworks` is empty and
passwords are not remembered), no scan options (the name filter and merge are
done here, after the scan), no way to cancel a scan or a join, no per-call
timeouts, and no link-quality or BSSID-level details for the current
network beyond what `currentNetwork` returns. `linkChanged` is not used.

## Portable Swift module

MobileWiFiPrivate holds the network record, password and association date
state. The C reference and platform adapter remain in MobileWiFi.
