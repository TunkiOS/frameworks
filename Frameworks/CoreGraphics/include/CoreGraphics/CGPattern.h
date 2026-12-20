#pragma once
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
typedef void (*CGPatternDrawPatternCallback)(void * _Nullable info, CGContextRef _Nullable context);
/// Releases client callback state.
typedef void (*CGPatternReleaseInfoCallback)(void * _Nullable info);
/// Callbacks for the cell and its lifetime.
struct CGPatternCallbacks {
    unsigned int version;
    CGPatternDrawPatternCallback _Nullable drawPattern;
    CGPatternReleaseInfoCallback _Nullable releaseInfo;
};
typedef struct CGPatternCallbacks CGPatternCallbacks;

/// Returns the Core Foundation type identity of a pattern.
extern CFTypeID CGPatternGetTypeID(void) API_AVAILABLE(macos(10.2), ios(2.0));
/// Creates a tiled pattern with client-provided drawing instructions.
extern CGPatternRef _Nullable CGPatternCreate(void * _Nullable info, CGRect bounds, CGAffineTransform matrix, CGFloat xStep, CGFloat yStep, CGPatternTiling tiling, bool isColored, const CGPatternCallbacks * _Nullable callbacks) API_AVAILABLE(macos(10.0), ios(2.0));
/// Retains a pattern.
extern CGPatternRef _Nullable CGPatternRetain(CGPatternRef _Nullable pattern) API_AVAILABLE(macos(10.0), ios(2.0));
/// Releases a pattern.
extern void CGPatternRelease(CGPatternRef _Nullable pattern) API_AVAILABLE(macos(10.0), ios(2.0));
