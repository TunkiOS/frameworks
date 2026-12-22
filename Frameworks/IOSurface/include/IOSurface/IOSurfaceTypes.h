#pragma once
#include <os/availability.h>
#include <IOSurface/IOSurfaceBase.h>

typedef uint32_t IOSurfaceID;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOSurfaceLockOptions : uint32_t;
typedef enum IOSurfaceLockOptions IOSurfaceLockOptions;

enum IOSurfaceLockOptions : uint32_t {
    kIOSurfaceLockReadOnly = 1,
    kIOSurfaceLockAvoidSync = 2
};
#else
typedef uint32_t IOSurfaceLockOptions;

enum {
    kIOSurfaceLockReadOnly = 1,
    kIOSurfaceLockAvoidSync = 2
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOSurfacePurgeabilityState : uint32_t;
typedef enum IOSurfacePurgeabilityState IOSurfacePurgeabilityState;

enum IOSurfacePurgeabilityState : uint32_t {
    kIOSurfacePurgeableNonVolatile = 0,
    kIOSurfacePurgeableVolatile = 1,
    kIOSurfacePurgeableEmpty = 2,
    kIOSurfacePurgeableKeepCurrent = 3
};
#else
typedef uint32_t IOSurfacePurgeabilityState;

enum {
    kIOSurfacePurgeableNonVolatile = 0,
    kIOSurfacePurgeableVolatile = 1,
    kIOSurfacePurgeableEmpty = 2,
    kIOSurfacePurgeableKeepCurrent = 3
};
#endif

enum {
    kIOSurfaceDefaultCache = 0,
    kIOSurfaceInhibitCache = 1,
    kIOSurfaceWriteThruCache = 2,
    kIOSurfaceCopybackCache = 3,
    kIOSurfaceWriteCombineCache = 4,
    kIOSurfaceCopybackInnerCache = 5
};

enum {
    kIOSurfaceMapCacheShift = 8,
    kIOSurfaceMapDefaultCache = kIOSurfaceDefaultCache << kIOSurfaceMapCacheShift,
    kIOSurfaceMapInhibitCache = kIOSurfaceInhibitCache << kIOSurfaceMapCacheShift,
    kIOSurfaceMapWriteThruCache = kIOSurfaceWriteThruCache << kIOSurfaceMapCacheShift,
    kIOSurfaceMapCopybackCache = kIOSurfaceCopybackCache << kIOSurfaceMapCacheShift,
    kIOSurfaceMapWriteCombineCache = kIOSurfaceWriteCombineCache << kIOSurfaceMapCacheShift,
    kIOSurfaceMapCopybackInnerCache = kIOSurfaceCopybackInnerCache << kIOSurfaceMapCacheShift
};

#ifdef __cplusplus
}
#endif
