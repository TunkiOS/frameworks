# AppSupport

A private framework with odds and ends for Apple's apps. It has no public header or documentation, so only the part that MobileTimer needs is
here: the cities of the world clock.

## Layout

- `include/AppSupport`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Private/Sources/AppSupportPrivate`: the cities, and finding them by name, country and time zone. It builds on Linux.
- `Sources`: `ALCity` and `ALCityManager`.

## The cities

They aren't Apple's. There is one for each zone in the time zone database's `/usr/share/zoneinfo/zone.tab`, which is in the public domain, and
some other large cities in `Place.swift`.

- The names of the cities are in English only. Those of the countries come from the locale.
- A city's number is made from its zone and name. It isn't the number that the city has in Apple's framework.
- No city has a number at a weather service.
- `ALCity` keeps the values it is given. Apple's replaces the names of a city whose number it knows with its own.

## Not implemented

Locales with their maps, the older kinds of identifiers, and all other classes and functions of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh AppSupport
swift test --filter AppSupportPrivateTests
```
