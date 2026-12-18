# Vision

The Swift overlay of the `Vision` module: `VNFaceLandmarkRegion2D`'s
points (`normalizedPoints`, `pointsInImage(imageSize:)`) as arrays of
`CGPoint`, and `precisionEstimatesPerPoint` and
`VNFaceObservation.faceCaptureQuality` as `Float` values. These are the
declarations the Swift 5.0 overlay Xcode ships as a file has, which
programs built against an SDK with that overlay bind to.

Vision's newer Swift API (the Swift request and observation types) lives in
the framework itself and is not part of this overlay.

It is compiled as the module `Vision` over the SDK's Objective-C headers:

    OVERLAY_TARGET=x86_64-apple-macos15.0 Scripts/build-overlay.sh Vision <output directory>

which writes `libswiftVision.dylib`, installed as
`/usr/lib/swift/libswiftVision.dylib`. `swiftc-flags` gives it the
`_swift_FORCE_LOAD_$_swiftVision` symbol programs built against the overlay
reference.

The Objective-C getters these properties shadow are reached through
`@objc` protocols declaring their selectors, as Swift code in the module
cannot name them past its own declarations.

`Scripts/check-overlay.sh` compares its symbols with the SDK's
`libswiftVision.tbd`: see the result below.
