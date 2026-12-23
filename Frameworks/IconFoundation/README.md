# IconFoundation

A private framework with the colors and pictures that IconServices makes icons of. It has no public header or documentation, so only the part
that programs with layered icons need is here.

## Layout

- `include/IconFoundation`: headers written for this project. The names and types are the ones the Objective-C runtime lists on macOS 27.0.
- `Sources`: `IFColor` and `IFImage`, over Core Graphics and Image I/O.

## Not implemented

Archives of colors and images, system colors, color spaces, layer data, asset catalogs and all other classes and functions of the framework.

## Checking

```sh
TEST_ON_MACOS=1 Scripts/test-implemented-framework.sh IconFoundation
```
