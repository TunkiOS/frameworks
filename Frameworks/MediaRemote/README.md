# MediaRemote

A private framework that knows what plays on this computer and on speakers and televisions nearby. It has no public header or documentation, so only
the part that programs need is here which look for a place to play to.

- `include/MediaRemote`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0, and the
  functions are in the SDK's list.
- `Sources`: `MRAVEndpoint` and `MRAVLocalEndpoint`, which is this computer, and the search for endpoints.

Nothing looks for speakers and televisions here: a search never finds any, and a program plays on this computer.

## Not implemented

What plays now, commands for it, volume, groups of devices, sessions with other people, and all other classes and functions of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh MediaRemote
```
