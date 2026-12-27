#pragma once

#include <TargetConditionals.h>
#include <Availability.h>
#include <CoreFoundation/CFBase.h>
#include <stdint.h>

CF_EXTERN_C_BEGIN
#pragma pack(push, 4)
#if TARGET_OS_IPHONE
/// Marks a declaration as available from a macOS version; empty for iOS and its relatives.
#define VT_AVAILABLE_STARTING(_ver)
#else
/// Marks a declaration as available from a macOS version; empty for iOS and its relatives.
#define VT_AVAILABLE_STARTING(_ver) __OSX_AVAILABLE_STARTING(__MAC_##_ver, __IPHONE_NA)
#endif

#ifndef VT_EXPORT
/// Declares what the framework exports, with C's linkage.
#ifdef __cplusplus
#define VT_EXPORT extern "C" __attribute__((visibility("default")))
#else
#define VT_EXPORT extern __attribute__((visibility("default")))
#endif
#endif

/// A point with 32-bit integer coordinates.
typedef struct VTInt32Point {
    /// The horizontal coordinate.
    int32_t x;
    /// The vertical coordinate.
    int32_t y;
} VTInt32Point;

/// A size with 32-bit integer sides.
typedef struct VTInt32Size {
    /// The horizontal extent.
    int32_t width;
    /// The vertical extent.
    int32_t height;
} VTInt32Size;
#pragma pack(pop)
CF_EXTERN_C_END
