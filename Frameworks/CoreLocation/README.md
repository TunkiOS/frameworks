# CoreLocation

A clean-room implementation of the Core Location framework. The headers are in `include/CoreLocation`, and most classes
are written in Swift with `@objc @implementation` (`Sources`). It re-exports _LocationEssentials, which has `CLLocation`
and coordinates.

The device's position comes from the platform layer: its library's location and permissions extensions
(`Sources/Platform.swift`). A platform that keeps no permissions lets every program know the location. With no platform
library there are no location services, and a request for authorization is refused.

## CoreLocationPrivate

The logic is in `Private`, a Swift module that builds on Linux too: the authorization, when updates begin and end and
which are passed on, places that are monitored, live updates, beacon identities, monitors' names, and the parts of an
address.

## What is here

- Location managers: authorization, updates with a distance filter and accuracy, one location, significant changes
  (every 500 meters), and circular regions, which all of a program's managers share.
- `CLMonitor` and its conditions and events, live updaters, and on iOS service sessions and background activity
  sessions.
- Regions, conditions, visits, headings, beacons and placemarks as values, with archives. The archives of regions,
  conditions and visits use the system's keys.

## What is not

- There is no compass, no beacon ranging and no visit detection. These answer with the documented error, or do nothing.
- There is no geocoding service: every request fails as it does with no network.
- Monitors keep their conditions only while the program runs, and regions don't start a program that isn't running.
- `setAllowsBackgroundLocationUpdates:` accepts any value. The system stops a program that hasn't declared the location
  background mode.
- The Swift interface (`CLLocationUpdate`, the `CLMonitor` actor and the others), and exports that no public header
  declares.

`CLPlacemark` has one initializer the headers don't declare,
`-initWithLocation:addressDictionary:region:areasOfInterest:`, for frameworks built on this one.

## Checking

The platform layer's C headers are found in `$TKP_INCLUDE`, or in a `tunki-platform` checkout beside this repository's.
The tests run over a platform library of their own (`Tests/MockPlatform.c`).

```sh
swift test --filter CoreLocationPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreLocation
Scripts/check-scaffold.py CoreLocation
```
