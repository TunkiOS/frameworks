#pragma once
#include <CoreGraphics/CGColorSpace.h>
#include <CoreGraphics/CGFunction.h>

/// A blend whose colors are supplied by a callback function.
typedef struct CF_BRIDGED_TYPE(id) CGShading *CGShadingRef;

/// The Core Foundation identity of a shading.
extern CFTypeID CGShadingGetTypeID(void) API_AVAILABLE(macos(10.2), ios(2.0));

/// Creates a shading varying along the specified axis.
extern CGShadingRef _Nullable CGShadingCreateAxial(CGColorSpaceRef _Nullable space, CGPoint start, CGPoint end,
    CGFunctionRef _Nullable function, bool extendStart, bool extendEnd) API_AVAILABLE(macos(10.2), ios(2.0));

/// Creates an axial shading with peak-brightness metadata.
extern CGShadingRef _Nullable CGShadingCreateAxialWithContentHeadroom(float headroom, CGColorSpaceRef _Nullable space,
    CGPoint start, CGPoint end, CGFunctionRef _Nullable function, bool extendStart, bool extendEnd)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

/// Creates a shading varying between two circles.
extern CGShadingRef _Nullable CGShadingCreateRadial(CGColorSpaceRef _Nullable space, CGPoint start, CGFloat startRadius,
    CGPoint end, CGFloat endRadius, CGFunctionRef _Nullable function, bool extendStart, bool extendEnd)
    API_AVAILABLE(macos(10.2), ios(2.0));

/// Creates a radial shading with peak-brightness metadata.
extern CGShadingRef _Nullable CGShadingCreateRadialWithContentHeadroom(float headroom, CGColorSpaceRef _Nullable space,
    CGPoint start, CGFloat startRadius, CGPoint end, CGFloat endRadius, CGFunctionRef _Nullable function,
    bool extendStart, bool extendEnd) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

/// Retains a shading.
extern CGShadingRef _Nullable CGShadingRetain(CGShadingRef _Nullable shading) API_AVAILABLE(macos(10.2), ios(2.0));

/// Releases a shading.
extern void CGShadingRelease(CGShadingRef _Nullable shading) API_AVAILABLE(macos(10.2), ios(2.0));

/// Returns the shading's recorded peak brightness.
extern float CGShadingGetContentHeadroom(CGShadingRef _Nullable shading)
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
