#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGGeometry.h>
#include <CoreFoundation/CFBase.h>
#include <stddef.h>

/// A function defined by a caller-supplied callback.
typedef struct CF_BRIDGED_TYPE(id) CGFunction *CGFunctionRef;

/// Evaluates a function's inputs to produce its outputs.
typedef void (*CGFunctionEvaluateCallback)(void * _Nullable info, const CGFloat * _Nonnull input, CGFloat * _Nonnull output);

/// Releases callback information when the function is destroyed.
typedef void (*CGFunctionReleaseInfoCallback)(void * _Nullable info);

/// The version and callbacks attached to a function.
struct CGFunctionCallbacks {
    unsigned int version;
    CGFunctionEvaluateCallback _Nullable evaluate;
    CGFunctionReleaseInfoCallback _Nullable releaseInfo;
};
typedef struct CGFunctionCallbacks CGFunctionCallbacks;

CF_IMPLICIT_BRIDGING_ENABLED

/// The Core Foundation identity of a function object.
CG_EXTERN CFTypeID CGFunctionGetTypeID(void)
    CF_SWIFT_NAME(getter:CGFunction.typeID()) API_AVAILABLE(macos(10.2), ios(2.0));

/// Creates a callback function with optional input and output bound pairs.
CG_EXTERN CGFunctionRef _Nullable CGFunctionCreate(void * _Nullable info, size_t domainDimension,
    const CGFloat * _Nullable domain, size_t rangeDimension, const CGFloat * _Nullable range,
    const CGFunctionCallbacks * _Nonnull callbacks)
    CF_SWIFT_NAME(CGFunction.init(info:domainDimension:domain:rangeDimension:range:callbacks:)) API_AVAILABLE(macos(10.2), ios(2.0));

/// Retains a function.
CG_EXTERN CGFunctionRef _Nullable CGFunctionRetain(CGFunctionRef _Nullable function)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.2), ios(2.0));

/// Releases a function.
CG_EXTERN void CGFunctionRelease(CGFunctionRef _Nullable function)
    CF_SWIFT_UNAVAILABLE("Swift counts the references itself") API_AVAILABLE(macos(10.2), ios(2.0));

CF_IMPLICIT_BRIDGING_DISABLED
