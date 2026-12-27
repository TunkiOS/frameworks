#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGColorSpace.h>
#include <CoreGraphics/CGFunction.h>

/// A blend whose colors are supplied by a callback function.
typedef struct CF_BRIDGED_TYPE(id) CGShading *CGShadingRef;

CF_IMPLICIT_BRIDGING_ENABLED

/// The Core Foundation identity of a shading.
CG_EXTERN CFTypeID CGShadingGetTypeID(void)
    CF_SWIFT_NAME(getter:CGShading.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));

/// Creates a shading varying along the specified axis.
CG_EXTERN CGShadingRef _Nullable CGShadingCreateAxial(CGColorSpaceRef _Nonnull space, CGPoint start, CGPoint end,
    CGFunctionRef _Nonnull function, bool extendStart, bool extendEnd)
    CF_SWIFT_NAME(CGShading.init(axialSpace:start:end:function:extendStart:extendEnd:)) API_AVAILABLE(macos(10.2), ios(2.0));

/// Creates an axial shading with peak-brightness metadata.
CG_EXTERN CGShadingRef _Nullable CGShadingCreateAxialWithContentHeadroom(float headroom, CGColorSpaceRef _Nonnull space,
    CGPoint start, CGPoint end, CGFunctionRef _Nonnull function, bool extendStart, bool extendEnd)
    CF_SWIFT_NAME(CGShading.init(axialHeadroom:space:start:end:function:extendStart:extendEnd:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

/// Creates a shading varying between two circles.
CG_EXTERN CGShadingRef _Nullable CGShadingCreateRadial(CGColorSpaceRef _Nonnull space, CGPoint start, CGFloat startRadius,
    CGPoint end, CGFloat endRadius, CGFunctionRef _Nonnull function, bool extendStart, bool extendEnd)
    CF_SWIFT_NAME(CGShading.init(radialSpace:start:startRadius:end:endRadius:function:extendStart:extendEnd:)) API_AVAILABLE(macos(10.2), ios(2.0));

/// Creates a radial shading with peak-brightness metadata.
CG_EXTERN CGShadingRef _Nullable CGShadingCreateRadialWithContentHeadroom(float headroom, CGColorSpaceRef _Nonnull space,
    CGPoint start, CGFloat startRadius, CGPoint end, CGFloat endRadius, CGFunctionRef _Nonnull function,
    bool extendStart, bool extendEnd)
    CF_SWIFT_NAME(CGShading.init(radialHeadroom:space:start:startRadius:end:endRadius:function:extendStart:extendEnd:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

/// Retains a shading.
CG_EXTERN CGShadingRef _Nullable CGShadingRetain(CGShadingRef _Nullable shading)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.2), ios(2.0));

/// Releases a shading.
CG_EXTERN void CGShadingRelease(CGShadingRef _Nullable shading)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.2), ios(2.0));

/// Returns the shading's recorded peak brightness.
CG_EXTERN float CGShadingGetContentHeadroom(CGShadingRef _Nullable shading)
    CF_SWIFT_NAME(getter:CGShading.contentHeadroom(self:)) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

CF_IMPLICIT_BRIDGING_DISABLED
