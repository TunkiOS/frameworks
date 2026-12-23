# GeoServices

The private framework under MapKit and Core Location. It has no public header or documentation, so only the classes that programs such as
clocks and weather apps are known to use are here: the sunrise and sunset almanac, the country, and searches for places.

## Layout

- `include/GeoServices`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Private/Sources/GeoServicesPrivate`: where the sun stands, the days around a time, and the state of a request. It builds on Linux.
- `Sources`: the classes.

## Behavior

- `GEOAlmanac` gives the sunrise, noon and sunset of three days. The current day is the first whose sunset is still to come. Unless a
  program says otherwise, the sun rises when it is 3 degrees below the horizon, as in Apple's.
- A day without a sunrise has the distant future for it, and the distant past for its sunset.
- The times differ from Apple's by a few seconds, and by some more where the sun crosses the altitude at a small angle.
- `GEOCountryConfiguration` takes the country from the current locale. Apple's can also ask its servers.

## Not implemented

- A map service: every search is answered with Core Location's error for no result (8), or with the one for a canceled search (10).
- `-[GEOAlmanac calculateGeocentricDirectionForSunX:Y:Z:]`, whose numbers weren't understood.
- The other traits of a request, what maps can do in a country, and all other classes and functions.

## Uncertain

Which errors Apple's gives a search without a result: finding out needs its servers. The type of the block for the network's activity.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh GeoServices
swift test --filter GeoServicesPrivateTests
```
