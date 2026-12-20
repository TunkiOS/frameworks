#pragma once
#include <CoreGraphics/CGColorSpace.h>
#include <CoreFoundation/CFArray.h>

/// A collection of colors positioned along a normalized gradient.
typedef struct CF_BRIDGED_TYPE(id) CGGradient *CGGradientRef;

/// Controls whether drawing extends beyond either end of the gradient.
typedef CF_OPTIONS(uint32_t, CGGradientDrawingOptions) {
    kCGGradientDrawsBeforeStartLocation = 1 << 0,
    kCGGradientDrawsAfterEndLocation = 1 << 1
};

/// The Core Foundation identity of a gradient.
extern CFTypeID CGGradientGetTypeID(void) API_AVAILABLE(macos(10.5), ios(2.0));

/// Creates a gradient from interleaved color and opacity values.
extern CGGradientRef _Nullable CGGradientCreateWithColorComponents(CGColorSpaceRef _Nullable space,
    const CGFloat * _Nullable components, const CGFloat * _Nullable locations, size_t count)
    API_AVAILABLE(macos(10.5), ios(2.0));

/// Creates a gradient from colors with specified peak-brightness metadata.
extern CGGradientRef _Nullable CGGradientCreateWithContentHeadroom(float headroom, CGColorSpaceRef _Nullable space,
    const CGFloat * _Nullable components, const CGFloat * _Nullable locations, size_t count)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

/// Creates a gradient from an array of color objects.
extern CGGradientRef _Nullable CGGradientCreateWithColors(CGColorSpaceRef _Nullable space,
    CFArrayRef _Nullable colors, const CGFloat * _Nullable locations) API_AVAILABLE(macos(10.5), ios(2.0));

/// Retains a gradient.
extern CGGradientRef _Nullable CGGradientRetain(CGGradientRef _Nullable gradient) API_AVAILABLE(macos(10.5), ios(2.0));

/// Releases a gradient.
extern void CGGradientRelease(CGGradientRef _Nullable gradient) API_AVAILABLE(macos(10.5), ios(2.0));

/// Returns the gradient's recorded peak brightness.
extern float CGGradientGetContentHeadroom(CGGradientRef _Nullable gradient)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
