#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGColorSpace.h>
#include <CoreFoundation/CFArray.h>

/// A collection of colors positioned along a normalized gradient.
typedef struct CF_BRIDGED_TYPE(id) CGGradient *CGGradientRef;

/// Controls whether drawing extends beyond either end of the gradient.
typedef CF_OPTIONS(uint32_t, CGGradientDrawingOptions) {
    kCGGradientDrawsBeforeStartLocation = 1 << 0,
    kCGGradientDrawsAfterEndLocation = 1 << 1
};

CF_IMPLICIT_BRIDGING_ENABLED

/// The Core Foundation identity of a gradient.
CG_EXTERN CFTypeID CGGradientGetTypeID(void)
    CF_SWIFT_NAME(getter:CGGradient.typeID()) API_AVAILABLE(macos(10.5), ios(2.0));

/// Creates a gradient from interleaved color and opacity values.
CG_EXTERN CGGradientRef _Nullable CGGradientCreateWithColorComponents(CGColorSpaceRef _Nonnull space,
    const CGFloat * _Nonnull components, const CGFloat * _Nullable locations, size_t count)
    CF_SWIFT_NAME(CGGradient.init(colorSpace:colorComponents:locations:count:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// Creates a gradient from colors with specified peak-brightness metadata.
CG_EXTERN CGGradientRef _Nullable CGGradientCreateWithContentHeadroom(float headroom, CGColorSpaceRef _Nonnull space,
    const CGFloat * _Nonnull components, const CGFloat * _Nullable locations, size_t count)
    CF_SWIFT_NAME(CGGradient.init(headroom:colorSpace:colorComponents:locations:count:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

/// Creates a gradient from an array of color objects.
CG_EXTERN CGGradientRef _Nullable CGGradientCreateWithColors(CGColorSpaceRef _Nullable space,
    CFArrayRef _Nonnull colors, const CGFloat * _Nullable locations)
    CF_SWIFT_NAME(CGGradient.init(colorsSpace:colors:locations:)) API_AVAILABLE(macos(10.5), ios(2.0));

/// Retains a gradient.
CG_EXTERN CGGradientRef _Nullable CGGradientRetain(CGGradientRef _Nullable gradient)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.5), ios(2.0));

/// Releases a gradient.
CG_EXTERN void CGGradientRelease(CGGradientRef _Nullable gradient)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.5), ios(2.0));

/// Returns the gradient's recorded peak brightness.
CG_EXTERN float CGGradientGetContentHeadroom(CGGradientRef _Nullable gradient)
    CF_SWIFT_NAME(getter:CGGradient.contentHeadroom(self:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

CF_IMPLICIT_BRIDGING_DISABLED
