# CoreWLAN

A clean-room implementation of the CoreWLAN framework: Objective-C headers
(`include/CoreWLAN`) and an implementation written in Swift with
`@objc @implementation` (`Sources`). Under it, every Wi-Fi operation goes
through the platform layer's Wi-Fi extension (`org.tunki.wifi`, see
`TKPWiFi.h`), and credentials go through its secret store
(`org.tunki.secrets`). The framework opens the platform library named by
`TKP_PLATFORM_LIBRARY` (default `libTunkiPlatform.dylib` or `.so`).

## CoreWLANPrivate

The logic lives in `Frameworks/CoreWLAN/Private`, a Swift module of the
root `Package.swift` (the `CoreWLAN` product holds it and the framework) that is also
built as a Swift-only framework (`Frameworks/CoreWLAN/Dependencies` lists it, and
`Scripts/build-framework.sh` builds it first). It holds the Wi-Fi service
(scan, join and event bookkeeping on one serial queue), scan-result matching
and merging, security and PHY-mode mapping, error codes, address formatting
and the credential store, all behind `WiFiBackend` and `SecretBackend`
protocols so they run against fakes in `swift test`. It imports
`FoundationEssentials` where that is available and falls back to Foundation
elsewhere. CoreWLAN is the thin layer on top: the Objective-C classes, the
platform library adapter (`Platform.swift`) and the translation to the
framework's ABI.

## Two generations of the API

- **Current** (macOS 10.10 and later): `CWWiFiClient`, `CWEventDelegate`,
  `CWInterface`, `CWNetwork`, `CWChannel`, `CWConfiguration` and its mutable
  form, `CWNetworkProfile` and its mutable form, the keychain functions of
  `CoreWLANUtil.h`, `CWMergeNetworks`, and all the enumerations and error
  codes.
- **First** (Mac OS X 10.6 and 10.7), declared deprecated next to the
  current one: the `CWInterface` calls that scan, associate and configure
  with parameter dictionaries (`scanForNetworksWithParameters:error:`,
  `associateToNetwork:parameters:error:`, `enableIBSSWithParameters:error:`,
  `setChannel:error:`, `commitConfiguration:error:`), the NSNumber-valued
  readers (`rssi`, `noise`, `txRate`, `txPower`, `phyMode`, `securityMode`,
  `opMode`, `interfaceState`, `channel`, `supportedChannels`,
  `supportedPHYModes`, the `supports...` questions), `CWNetwork`'s matching
  readers, `CWWirelessProfile`, `CW8021XProfile`, the old `CWConfiguration`
  properties, the `kCWSecurityMode`, `kCWPHYMode`, `kCWOpMode`,
  `kCWInterfaceState` and `kCWScanType` values, the `kCWScanKey`,
  `kCWAssocKey` and `kCWIBSSKey` dictionary keys, and the `kCW...Notification`
  names. `CWInterface`'s first-generation readers are properties, as they
  were then.

## What the platform can and cannot do

Supported: listing interfaces, hardware address, power on and off, scanning
(waiting for the result, up to 20 seconds), joining an open or passphrase
network (up to 30 seconds), leaving, the current network (SSID, BSSID, RSSI,
channel, band, security), change events (power, SSID, BSSID, link, link
quality, scan cache), and storing Wi-Fi passwords and enterprise user names
and passwords.

Reported as `kCWNotSupportedErr`: setting the channel, a pairwise master key
or a WEP key, ad hoc networks, enterprise (802.1X) joins, committing a
configuration. Enterprise identities (`CWKeychain...Identity...`) answer
`errSecUnimplemented`. Values the platform does not report read as neutral:
noise `0`, transmit rate `0`, transmit power `0`, country code `nil`,
supported channels `nil`, channel width unknown, information elements `nil`.
A configuration read from an interface is empty. Hidden networks come back
with a `nil` SSID whether or not `includeHidden` is set.

Gaps in `TKPWiFi.h` that limit this: no channel width, no noise or transmit
rate, no country code, no information elements, no scan options (hidden
probing, channel list), no saved-network store, no ad hoc or enterprise join,
and no way to cancel a scan.

## Choices worth knowing

- Callbacks reach a delegate on the main queue; notifications of the first
  generation are posted on the platform queue, with the interface name as
  the object.
- The first generation's declarations (method and property names, the
  parameter dictionary keys' symbols, the numeric values of the security
  mode, PHY mode, operating mode, interface state and scan type sets, the
  old error names, and the notification symbols) were checked against the
  published headers of that release and match. **Not confirmed:** the string
  values behind the `kCWScanKey`, `kCWAssocKey` and `kCWIBSSKey` symbols,
  the notification names and the error domain. The headers declare these as
  extern constants without their text. Programs that use the symbols are
  unaffected; programs that hard-code the strings may not match.
- Deprecation of the first generation is marked with a plain deprecation
  attribute: Swift treats an API deprecated before macOS 10.10 as
  unavailable, which would hide it from Swift callers.
- Availability attributes in the headers are macOS-only (`CWDefines.h`), so
  the framework also builds for iOS targets for packaging and testing.

## Building and testing

```sh
Scripts/build-framework.sh CoreWLAN
Scripts/test-corewlan.sh
```

The tests load a C mock of the platform library (`Tests/MockPlatform.c`)
with one interface and four networks in range, and run once with the Wi-Fi
extension and once without it.

## Sources

Apple's public documentation and the SDK's headers for declarations
(names, signatures, enumeration values), the `.tbd` for exported symbol
names, and the platform layer's headers. No implementation source of any
Apple library was used. The first generation's declarations and values were
taken from the declarations published for those releases.
