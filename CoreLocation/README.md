# CoreLocation

The Swift overlay of the `CoreLocation` module: `CLLocationCoordinate2D`
bridged to `NSValue`, `CLMonitor` (an actor monitoring circular and
beacon conditions, its events an async sequence) over the Objective-C
`CLMonitor`, `CLLocationUpdate.liveUpdates(_:)` over
`CLLocationUpdater`, the beacon constraint's numbers as `UInt16`s and
`CLError`'s alternate region. Its declarations are the module's public API
and binary interface, which programs built against the SDK link to; the
code behind them is this project's own. It covers what the Swift 5.0
overlay Xcode ships as a file has and the newer API beside it.

It is compiled as the module `CoreLocation` over the SDK's Objective-C
headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh CoreLocation <output directory>

which writes `libswiftCoreLocation.dylib`, installed as
`/usr/lib/swift/libswiftCoreLocation.dylib`. It builds for
`x86_64-apple-macos15.0`, `arm64-apple-macos15.0`, `arm64-apple-ios18.0`
and `x86_64-apple-ios18.0-simulator`. `swiftc-flags` gives it the
`_swift_FORCE_LOAD_$_swiftCoreLocation` symbol programs built against the
overlay reference.

How it works:

- `CLServiceSession` and `CLBackgroundActivitySession` are unavailable on
  macOS, as in the SDK (their Objective-C classes are too): they are here
  for the symbols the SDK's stub lists for the library it shares with Mac
  Catalyst, and their initializers trap.
- A monitor's events are delivered on a queue of its own into the async
  sequence `events`, which one iteration consumes.
- `add(_:identifier:)` monitors circular and beacon conditions, the kinds
  Core Location has; it ignores a condition of a kind of the program's own.
  A record or event's condition of a kind the overlay doesn't know is kept
  as the Objective-C object's keyed archive, so it can be handed back.
- The conditions' `Codable` form is this overlay's own (latitude,
  longitude and radius; UUID, major and minor).
- Each iteration of `liveUpdates(_:)` has its own `CLLocationUpdater`,
  invalidated when the iteration ends.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftCoreLocation.tbd`. What it still lacks (135) has no declaration
in the SDK's interface or headers to go by:

- `CLLivePlaceContext` and `CLHistoricalPlaceContext` (their places and
  properties);
- `CLLocationManager`'s `liveUpdates(_:)`, `serviceSession()`,
  `backgroundActivitySession()` and `historicalUpdates`, and
  `CLLocationUpdate.historicalUpdates`;
- `CLServiceSession`'s `Requirement`, `VisitHistoryRequirement` and
  `LearnedRoutesRequirement`, its `init(requirement:)` and
  `init(requirement:locationManager:)`, `_locationIntelligenceDiagnostics`,
  and the diagnostic properties beyond the interface's (`accuracyLimited`,
  visit history and learned routes);
- `CLMonitor.CircularGeographicCondition`'s `requiresWirelessClientInfo`
  and `CLLocationUpdate.LiveConfiguration.wirelessClientInfo`.
