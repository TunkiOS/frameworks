# MapKit

The public C and Objective-C interface of MapKit for 64-bit macOS. Nothing in it has behavior yet:
every function and method stops the program when it is called.

## What is here

- 77 headers, with the declarations the SDK fixes.
- Placeholders for 74 classes and 18 functions (`Sources/Placeholders.m`).
- 105 constants, with the values the system's library holds (`Sources/PlaceholderData.m`).

## What is not

- Inline functions, which compile into the program: `MKCoordinateRegionMake`, `MKCoordinateSpanMake`, `MKMapPointEqualToPoint`, `MKMapPointMake`, `MKMapRectEqualToRect`, `MKMapRectGetHeight`, `MKMapRectGetMaxX`, `MKMapRectGetMaxY`, `MKMapRectGetMidX`, `MKMapRectGetMidY`, `MKMapRectGetMinX`, `MKMapRectGetMinY` and 9 more.
- Function-like macros: `MK_CLASS_AVAILABLE`.
- Exports that no public header declares, and any Swift interface.

## Checking

```sh
FRAMEWORK_TARGET=arm64-apple-macos26.0 Scripts/build-implemented-framework.sh MapKit .build/scaffolds/MapKit
Scripts/check-scaffold.py MapKit
```
