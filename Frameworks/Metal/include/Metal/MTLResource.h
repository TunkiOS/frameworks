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

/// Whether memory can be taken away.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLPurgeableState : NSUInteger {
    /// Only asks.
    MTLPurgeableStateKeepCurrent = 1,
    /// It has to be kept.
    MTLPurgeableStateNonVolatile = 2,
    /// It can be thrown away when memory is short.
    MTLPurgeableStateVolatile = 3,
    /// It isn't needed any more.
    MTLPurgeableStateEmpty = 4
};
enum __attribute__((enum_extensibility(open))) MTLCPUCacheMode : NSUInteger;
typedef enum MTLCPUCacheMode MTLCPUCacheMode;

/// What the CPU does with memory.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCPUCacheMode : NSUInteger {
    /// The CPU reads and writes.
    MTLCPUCacheModeDefaultCache = 0,
    /// The CPU only writes.
    MTLCPUCacheModeWriteCombined = 1
};
enum __attribute__((enum_extensibility(open))) MTLStorageMode : NSUInteger;
typedef enum MTLStorageMode MTLStorageMode;

/// Who can use memory.
enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLStorageMode : NSUInteger {
    /// Both processors use the same memory.
    MTLStorageModeShared = 0,
    /// Each processor has a copy, and the program keeps them alike.
    MTLStorageModeManaged API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios) = 1,
    /// Only the GPU uses it.
    MTLStorageModePrivate = 2,
    /// The tile's memory was too small.
    MTLStorageModeMemoryless API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = 3
};
enum __attribute__((enum_extensibility(open))) MTLHazardTrackingMode : NSUInteger;
typedef enum MTLHazardTrackingMode MTLHazardTrackingMode;

/// Who keeps work in order.
enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLHazardTrackingMode : NSUInteger {
    /// As usual.
    MTLHazardTrackingModeDefault = 0,
    /// The program keeps work that uses it in order.
    MTLHazardTrackingModeUntracked = 1,
    /// Metal keeps work that uses it in order.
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

/// All that together, as bits.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLResourceOptions : NSUInteger {
    /// The bits for the CPU cache mode "default cache".
    MTLResourceCPUCacheModeDefaultCache = MTLCPUCacheModeDefaultCache << 0,
    /// The bits for the CPU cache mode "write combined".
    MTLResourceCPUCacheModeWriteCombined = MTLCPUCacheModeWriteCombined << 0,
    /// The bits for the storage mode "shared".
    MTLResourceStorageModeShared API_AVAILABLE(macos(10.11), ios(9.0)) = MTLStorageModeShared << 4,
    /// The bits for the storage mode "managed".
    MTLResourceStorageModeManaged API_DEPRECATED("No longer supported.", macos(10.11, 27.0), macCatalyst(13.0, 27.0)) API_UNAVAILABLE(ios) = MTLStorageModeManaged << 4,
    /// The bits for the storage mode "private".
    MTLResourceStorageModePrivate API_AVAILABLE(macos(10.11), ios(9.0)) = MTLStorageModePrivate << 4,
    /// The bits for the storage mode "memoryless".
    MTLResourceStorageModeMemoryless API_AVAILABLE(macos(11.0), macCatalyst(14.0), ios(10.0)) = MTLStorageModeMemoryless << 4,
    /// The bits for the hazard tracking mode "default".
    MTLResourceHazardTrackingModeDefault API_AVAILABLE(macos(10.13), ios(10.0)) = MTLHazardTrackingModeDefault << 8,
    /// The bits for the hazard tracking mode "untracked".
    MTLResourceHazardTrackingModeUntracked API_AVAILABLE(macos(10.13), ios(10.0)) = MTLHazardTrackingModeUntracked << 8,
    /// The bits for the hazard tracking mode "tracked".
    MTLResourceHazardTrackingModeTracked API_AVAILABLE(macos(10.15), ios(13.0)) = MTLHazardTrackingModeTracked << 8,
    /// The bits for the CPU cache mode "default".
    MTLResourceOptionCPUCacheModeDefault API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) = MTLResourceCPUCacheModeDefaultCache,
    /// The bits for the CPU cache mode "write combined".
    MTLResourceOptionCPUCacheModeWriteCombined API_DEPRECATED("No longer supported.", macos(10.11, 13.0), ios(8.0, 16.0)) = MTLResourceCPUCacheModeWriteCombined
};
enum __attribute__((enum_extensibility(open))) MTLSparsePageSize : NSInteger;
typedef enum MTLSparsePageSize MTLSparsePageSize;

/// How large the pieces of memory are.
enum API_AVAILABLE(macos(13.0), ios(16.0)) MTLSparsePageSize : NSInteger {
    /// 16 kilobytes.
    MTLSparsePageSize16 = 101,
    /// 64 kilobytes.
    MTLSparsePageSize64 = 102,
    /// 256 kilobytes.
    MTLSparsePageSize256 = 103
};
enum __attribute__((enum_extensibility(open))) MTLBufferSparseTier : NSInteger;
typedef enum MTLBufferSparseTier MTLBufferSparseTier;

/// Whether a buffer can have memory in pieces.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLBufferSparseTier : NSInteger {
    /// Nothing.
    MTLBufferSparseTierNone = 0,
    /// Tier 1.
    MTLBufferSparseTier1 = 1
};
enum __attribute__((enum_extensibility(open))) MTLTextureSparseTier : NSInteger;
typedef enum MTLTextureSparseTier MTLTextureSparseTier;

/// Whether a texture can have memory in pieces.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLTextureSparseTier : NSInteger {
    /// Nothing.
    MTLTextureSparseTierNone = 0,
    /// Tier 1.
    MTLTextureSparseTier1 = 1,
    /// Tier 2.
    MTLTextureSparseTier2 = 2
};
@protocol MTLDevice;
@protocol MTLHeap;

/// Memory that a GPU uses.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLResource <MTLAllocation>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// The cpu cache mode.
@property (readonly) MTLCPUCacheMode cpuCacheMode;
/// The storage mode.
@property (readonly) MTLStorageMode storageMode API_AVAILABLE(ios(9.0), macos(10.11));
/// The hazard tracking mode.
@property (readonly) MTLHazardTrackingMode hazardTrackingMode API_AVAILABLE(ios(13.0), macos(10.15));
/// The resource options.
@property (readonly) MTLResourceOptions resourceOptions API_AVAILABLE(ios(13.0), macos(10.15));
/// Sets whether its memory can be taken away, and returns how it was.
- (MTLPurgeableState)setPurgeableState:(MTLPurgeableState)state;
/// The heap.
@property (readonly, nullable) id<MTLHeap> heap API_AVAILABLE(ios(10.0), macos(10.13));
/// Where it starts, in bytes: heap.
@property (readonly) NSUInteger heapOffset API_AVAILABLE(ios(13.0), macos(10.15));
/// How many bytes it takes.
@property (readonly) NSUInteger allocatedSize API_AVAILABLE(ios(11.0), macos(10.13));
/// Lets others in the heap use its memory.
- (void)makeAliasable API_AVAILABLE(macos(10.13), ios(10.0));
/// Whether others in the heap can use its memory.
- (BOOL)isAliasable API_AVAILABLE(macos(10.13), ios(10.0));
/// Says which program its memory counts for.
- (kern_return_t)setOwnerWithIdentity:(task_id_token_t)task_id_token API_AVAILABLE(ios(17.4), watchos(10.4), tvos(17.4), macos(14.4));
@end

#ifdef __cplusplus
}
#endif
