#pragma once
#include <os/availability.h>
#include <IOSurface/IOSurfaceBase.h>

/// A number that names a surface.
typedef uint32_t IOSurfaceID;

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOSurfaceLockOptions : uint32_t;
typedef enum IOSurfaceLockOptions IOSurfaceLockOptions;

/// What a lock is for.
enum IOSurfaceLockOptions : uint32_t {
    /// The contents are only read, so the seed stays.
    kIOSurfaceLockReadOnly = 1,
    /// Don't lock if the contents have to be fetched from a graphics processor first. Here they never do.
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

/// Whether the system may take memory back.
enum IOSurfacePurgeabilityState : uint32_t {
    /// It has to be kept.
    kIOSurfacePurgeableNonVolatile = 0,
    /// It may be taken when memory is short. Here it never is.
    kIOSurfacePurgeableVolatile = 1,
    /// The contents aren't needed any more.
    kIOSurfacePurgeableEmpty = 2,
    /// Don't change the state, only tell it.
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
    /// The usual use of the processor's cache.
    kIOSurfaceDefaultCache = 0,
    /// Reads and writes go past the cache.
    kIOSurfaceInhibitCache = 1,
    /// Writes go to the memory and the cache at once.
    kIOSurfaceWriteThruCache = 2,
    /// Writes reach the memory when the cache lets go of them.
    kIOSurfaceCopybackCache = 3,
    /// Writes are gathered, and nothing is cached for reading.
    kIOSurfaceWriteCombineCache = 4,
    /// As copyback, but only in the caches nearest to the processor.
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
