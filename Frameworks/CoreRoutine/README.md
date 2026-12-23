# CoreRoutine

A private framework that learns where the user is often, such as at home and at work. It has no public header or documentation, so only the part
that programs need is here which ask for those places.

- `include/CoreRoutine`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Sources`: `RTLocation`, `RTLocationOfInterest` and `RTLocationOfInterestVisit`, which hold values, and `RTRoutineManager`.

Nobody watches here where the user goes. Every question for places is answered with an empty list and no error, so that a program goes on without them.

## Not implemented

Places on the map, archives, predictions, vehicles, trips, people nearby, and all other classes and functions of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh CoreRoutine
```
