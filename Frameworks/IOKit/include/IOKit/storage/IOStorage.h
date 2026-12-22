#pragma once
#include <os/availability.h>
#include <sys/kernel_types.h>
#include <IOKit/IOTypes.h>

#define kIOStorageClass "IOStorage"
#define kIOStorageCategory "IOStorage"
#define kIOStorageFeaturesKey "IOStorageFeatures"
#define kIOStorageFeatureBarrier "Barrier"
#define kIOStorageFeatureForceUnitAccess "Force Unit Access"
#define kIOStorageFeaturePriority "Priority"
#define kIOStorageFeatureUnmap "Unmap"
#define kIOStorageFeatureQueuedFlush "QueuedFlush"

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIOStorageUnmapOptionNone = 0,
    kIOStorageUnmapOptionWhole = 1,
    kIOStorageUnmapOptionReserved = 4294967294U
};
typedef UInt32 IOStorageUnmapOptions;

#ifdef __cplusplus
}
#endif
