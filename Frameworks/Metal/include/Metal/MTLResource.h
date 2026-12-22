#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLAllocation.h>
#import <mach/mach.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLPurgeableState : NSUInteger;
typedef enum MTLPurgeableState MTLPurgeableState;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLPurgeableState : NSUInteger {
    MTLPurgeableStateKeepCurrent = 1,
    MTLPurgeableStateNonVolatile = 2,
    MTLPurgeableStateVolatile = 3,
    MTLPurgeableStateEmpty = 4
};
enum __attribute__((enum_extensibility(open))) MTLCPUCacheMode : NSUInteger;
typedef enum MTLCPUCacheMode MTLCPUCacheMode;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCPUCacheMode : NSUInteger {
    MTLCPUCacheModeDefaultCache = 0,
    MTLCPUCacheModeWriteCombined = 1
};
enum __attribute__((enum_extensibility(open))) MTLStorageMode : NSUInteger;
typedef enum MTLStorageMode MTLStorageMode;

enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLStorageMode : NSUInteger {
    MTLStorageModeShared = 0,
    MTLStorageModeManaged API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios) = 1,
    MTLStorageModePrivate = 2,
    MTLStorageModeMemoryless API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = 3
};
enum __attribute__((enum_extensibility(open))) MTLHazardTrackingMode : NSUInteger;
typedef enum MTLHazardTrackingMode MTLHazardTrackingMode;

enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLHazardTrackingMode : NSUInteger {
    MTLHazardTrackingModeDefault = 0,
    MTLHazardTrackingModeUntracked = 1,
    MTLHazardTrackingModeTracked = 2
};

#define MTLResourceCPUCacheModeShift 0
#define MTLResourceCPUCacheModeMask (0xfUL << MTLResourceCPUCacheModeShift)
#define MTLResourceStorageModeShift 4
#define MTLResourceStorageModeMask (0xfUL << MTLResourceStorageModeShift)
#define MTLResourceHazardTrackingModeShift 8
#define MTLResourceHazardTrackingModeMask (0x3UL << MTLResourceHazardTrackingModeShift)

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLResourceOptions : NSUInteger;
typedef enum MTLResourceOptions MTLResourceOptions;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLResourceOptions : NSUInteger {
    MTLResourceCPUCacheModeDefaultCache = MTLCPUCacheModeDefaultCache << 0,
    MTLResourceCPUCacheModeWriteCombined = MTLCPUCacheModeWriteCombined << 0,
    MTLResourceStorageModeShared API_AVAILABLE(macos(10.11), ios(9.0)) = MTLStorageModeShared << 4,
    MTLResourceStorageModeManaged API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios) = MTLStorageModeManaged << 4,
    MTLResourceStorageModePrivate API_AVAILABLE(macos(10.11), ios(9.0)) = MTLStorageModePrivate << 4,
    MTLResourceStorageModeMemoryless API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = MTLStorageModeMemoryless << 4,
    MTLResourceHazardTrackingModeDefault API_AVAILABLE(macos(10.13), ios(10.0)) = MTLHazardTrackingModeDefault << 8,
    MTLResourceHazardTrackingModeUntracked API_AVAILABLE(macos(10.13), ios(10.0)) = MTLHazardTrackingModeUntracked << 8,
    MTLResourceHazardTrackingModeTracked API_AVAILABLE(macos(10.15), ios(13.0)) = MTLHazardTrackingModeTracked << 8,
    MTLResourceOptionCPUCacheModeDefault API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) = MTLResourceCPUCacheModeDefaultCache,
    MTLResourceOptionCPUCacheModeWriteCombined API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) = MTLResourceCPUCacheModeWriteCombined
};
enum __attribute__((enum_extensibility(open))) MTLSparsePageSize : NSInteger;
typedef enum MTLSparsePageSize MTLSparsePageSize;

enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLSparsePageSize : NSInteger {
    MTLSparsePageSize16 = 101,
    MTLSparsePageSize64 = 102,
    MTLSparsePageSize256 = 103
};
enum __attribute__((enum_extensibility(open))) MTLBufferSparseTier : NSInteger;
typedef enum MTLBufferSparseTier MTLBufferSparseTier;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLBufferSparseTier : NSInteger {
    MTLBufferSparseTierNone = 0,
    MTLBufferSparseTier1 = 1
};
enum __attribute__((enum_extensibility(open))) MTLTextureSparseTier : NSInteger;
typedef enum MTLTextureSparseTier MTLTextureSparseTier;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLTextureSparseTier : NSInteger {
    MTLTextureSparseTierNone = 0,
    MTLTextureSparseTier1 = 1,
    MTLTextureSparseTier2 = 2
};
@protocol MTLDevice;
@protocol MTLHeap;

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLResource <MTLAllocation>
@property (copy, atomic, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly) MTLCPUCacheMode cpuCacheMode;
@property (readonly) MTLStorageMode storageMode API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly) MTLHazardTrackingMode hazardTrackingMode API_AVAILABLE(ios(13.0), macos(10.15));
@property (readonly) MTLResourceOptions resourceOptions API_AVAILABLE(ios(13.0), macos(10.15));
- (MTLPurgeableState)setPurgeableState:(MTLPurgeableState)state;
@property (readonly, nullable) id<MTLHeap> heap API_AVAILABLE(ios(10.0), macos(10.13));
@property (readonly) NSUInteger heapOffset API_AVAILABLE(ios(13.0), macos(10.15));
@property (readonly) NSUInteger allocatedSize API_AVAILABLE(ios(11.0), macos(10.13));
- (void)makeAliasable API_AVAILABLE(macos(10.13), ios(10.0));
- (BOOL)isAliasable API_AVAILABLE(macos(10.13), ios(10.0));
- (kern_return_t)setOwnerWithIdentity:(task_id_token_t)task_id_token API_AVAILABLE(ios(17.4), watchos(10.4), tvos(17.4), macos(14.4));
@end

#ifdef __cplusplus
}
#endif
