#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreFoundation/CFBase.h>
#include <CoreGraphics/CGAffineTransform.h>

/// Reusable drawing instructions for a tiled cell.
typedef struct CF_BRIDGED_TYPE(id) CGPattern *CGPatternRef;
#include <CoreGraphics/CGContext.h>

/// Selects how a cell can be adjusted when tiling.
typedef CF_ENUM(int32_t, CGPatternTiling) {
    kCGPatternTilingNoDistortion,
    kCGPatternTilingConstantSpacingMinimalDistortion,
    kCGPatternTilingConstantSpacing
};

/// Draws a single pattern cell.
typedef void (*CGPatternDrawPatternCallback)(void * _Nullable info, CGContextRef _Nonnull context);
/// Releases client callback state.
typedef void (*CGPatternReleaseInfoCallback)(void * _Nullable info);
/// Callbacks for the cell and its lifetime.
struct CGPatternCallbacks {
    unsigned int version;
    CGPatternDrawPatternCallback _Nullable drawPattern;
    CGPatternReleaseInfoCallback _Nullable releaseInfo;
};
typedef struct CGPatternCallbacks CGPatternCallbacks;

CF_IMPLICIT_BRIDGING_ENABLED

/// Returns the Core Foundation type identity of a pattern.
CG_EXTERN CFTypeID CGPatternGetTypeID(void)
    CF_SWIFT_NAME(getter:CGPattern.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));
/// Creates a tiled pattern with client-provided drawing instructions.
CG_EXTERN CGPatternRef _Nullable CGPatternCreate(void * _Nullable info, CGRect bounds, CGAffineTransform matrix, CGFloat xStep, CGFloat yStep, CGPatternTiling tiling, bool isColored, const CGPatternCallbacks * _Nonnull callbacks)
    CF_SWIFT_NAME(CGPattern.init(info:bounds:matrix:xStep:yStep:tiling:isColored:callbacks:)) API_AVAILABLE(macos(10.0), ios(2.0));
/// Retains a pattern.
CG_EXTERN CGPatternRef _Nullable CGPatternRetain(CGPatternRef _Nullable pattern)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases a pattern.
CG_EXTERN void CGPatternRelease(CGPatternRef _Nullable pattern)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.0), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
