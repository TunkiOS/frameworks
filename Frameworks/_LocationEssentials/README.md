# _LocationEssentials

A clean-room implementation of the _LocationEssentials framework, which holds the parts of Core Location that other
frameworks share: `CLLocation`, `CLFloor`, `CLLocationSourceInformation`, coordinates and their constants. The headers
are in `include/_LocationEssentials`, and the classes are written in Swift with `@objc @implementation` (`Sources`).
Core Location re-exports it.

## _LocationEssentialsPrivate

The logic is in `Private`, a Swift module that builds on Linux too: valid coordinates, distances, and a location's
values and description.

Distances are measured on the WGS 84 ellipsoid: with Vincenty's inverse method, or on a plane when the places are
less than 2 degrees of latitude and 3 of longitude apart. Compared with macOS 27 at 214 pairs of places, the results
agree to within a centimeter.

## What differs

- Places that are opposite each other, or nearly, are half a meridian apart here (20,003,931 meters). The system
  answers up to 34 kilometers more on the equator, and 11 meters less elsewhere.
- For near places the system can reuse the ellipsoid's radii from the distance it measured before, so its answer
  depends on the order of the calls. Here it does not.
- Archives have the values the public interface can read. The system writes more keys and does not need them.

## Checking

```sh
swift test --filter _LocationEssentialsPrivateTests
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh _LocationEssentials
Scripts/check-scaffold.py _LocationEssentials
```
