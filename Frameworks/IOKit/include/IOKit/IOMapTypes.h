#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIODefaultMemoryType = 0
};

enum {
    kIODefaultCache = 0,
    kIOInhibitCache = 1,
    kIOWriteThruCache = 2,
    kIOCopybackCache = 3,
    kIOWriteCombineCache = 4,
    kIOCopybackInnerCache = 5,
    kIOPostedWrite = 6,
    kIORealTimeCache = 7,
    kIOPostedReordered = 8,
    kIOPostedCombinedReordered = 9
};

enum {
    kIOMapAnywhere = 1,
    kIOMapCacheMask = 3840,
    kIOMapCacheShift = 8,
    kIOMapDefaultCache = kIODefaultCache << kIOMapCacheShift,
    kIOMapInhibitCache = kIOInhibitCache << kIOMapCacheShift,
    kIOMapWriteThruCache = kIOWriteThruCache << kIOMapCacheShift,
    kIOMapCopybackCache = kIOCopybackCache << kIOMapCacheShift,
    kIOMapWriteCombineCache = kIOWriteCombineCache << kIOMapCacheShift,
    kIOMapCopybackInnerCache = kIOCopybackInnerCache << kIOMapCacheShift,
    kIOMapPostedWrite = kIOPostedWrite << kIOMapCacheShift,
    kIOMapRealTimeCache = kIORealTimeCache << kIOMapCacheShift,
    kIOMapPostedReordered = kIOPostedReordered << kIOMapCacheShift,
    kIOMapPostedCombinedReordered = kIOPostedCombinedReordered << kIOMapCacheShift,
    kIOMapUserOptionsMask = 4095,
    kIOMapReadOnly = 4096,
    kIOMapStatic = 16777216,
    kIOMapReference = 33554432,
    kIOMapUnique = 67108864,
    kIOMapPrefault = 268435456,
    kIOMapOverwrite = 536870912,
    kIOMapGuardedMask = 3221225472U,
    kIOMapGuardedSmall = 1073741824,
    kIOMapGuardedLarge = 2147483648U
};

#ifdef __cplusplus
}
#endif
