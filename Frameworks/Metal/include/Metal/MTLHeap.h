#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLAllocation.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLBuffer.h>
#import <Metal/MTLTexture.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLAccelerationStructure.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLHeapType : NSInteger;
typedef enum MTLHeapType MTLHeapType;

/// How a heap gives memory.
enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLHeapType : NSInteger {
    /// Automatic.
    MTLHeapTypeAutomatic = 0,
    /// Placement.
    MTLHeapTypePlacement = 1,
    /// Sparse.
    MTLHeapTypeSparse API_AVAILABLE(macos(11.0), macCatalyst(14.0), tvos(16.0)) = 2
};

/// Describes a heap.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(10.0))
@interface MTLHeapDescriptor : NSObject <NSCopying>
/// The size.
@property (readwrite, nonatomic) NSUInteger size;
/// The storage mode.
@property (readwrite, nonatomic) MTLStorageMode storageMode;
/// The cpu cache mode.
@property (readwrite, nonatomic) MTLCPUCacheMode cpuCacheMode;
/// The sparse page size.
@property (readwrite, nonatomic) MTLSparsePageSize sparsePageSize API_AVAILABLE(ios(16.0), macos(13.0));
/// The hazard tracking mode.
@property (readwrite, nonatomic) MTLHazardTrackingMode hazardTrackingMode API_AVAILABLE(ios(13.0), macos(10.15));
/// The resource options.
@property (readwrite, nonatomic) MTLResourceOptions resourceOptions API_AVAILABLE(ios(13.0), macos(10.15));
/// The type.
@property (readwrite, nonatomic) MTLHeapType type API_AVAILABLE(ios(13.0), macos(10.15));
/// The most there can be: compatible placement sparse page size.
@property (readwrite, nonatomic) MTLSparsePageSize maxCompatiblePlacementSparsePageSize API_AVAILABLE(ios(26.0), macos(26.0));
@end

/// Memory for several resources.
API_AVAILABLE(ios(10.0), macos(10.13))
@protocol MTLHeap <MTLAllocation>
/// A name for looking at later.
@property (copy, atomic, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// The storage mode.
@property (readonly) MTLStorageMode storageMode;
/// The cpu cache mode.
@property (readonly) MTLCPUCacheMode cpuCacheMode;
/// The hazard tracking mode.
@property (readonly) MTLHazardTrackingMode hazardTrackingMode API_AVAILABLE(ios(13.0), macos(10.15));
/// The resource options.
@property (readonly) MTLResourceOptions resourceOptions API_AVAILABLE(ios(13.0), macos(10.15));
/// The size.
@property (readonly) NSUInteger size;
/// The used size.
@property (readonly) NSUInteger usedSize;
/// The current allocated size.
@property (readonly) NSUInteger currentAllocatedSize API_AVAILABLE(ios(11.0), macos(10.13));
/// How much memory is left in one piece.
- (NSUInteger)maxAvailableSizeWithAlignment:(NSUInteger)alignment;
/// Makes a buffer.
- (nullable id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options;
/// Makes a texture.
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor;
/// Sets whether its memory can be taken away, and returns how it was.
- (MTLPurgeableState)setPurgeableState:(MTLPurgeableState)state;
/// The type.
@property (readonly) MTLHeapType type API_AVAILABLE(ios(13.0), macos(10.15));
/// Makes a buffer.
- (nullable id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options offset:(NSUInteger)offset API_AVAILABLE(macos(10.15), ios(13.0));
/// Makes a texture.
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor offset:(NSUInteger)offset API_AVAILABLE(macos(10.15), ios(13.0));
/// Makes an acceleration structure.
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithSize:(NSUInteger)size API_AVAILABLE(macos(13.0), ios(16.0));
/// Makes an acceleration structure.
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor API_AVAILABLE(macos(13.0), ios(16.0));
/// Makes an acceleration structure.
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithSize:(NSUInteger)size offset:(NSUInteger)offset API_AVAILABLE(macos(13.0), ios(16.0));
/// Makes an acceleration structure.
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor offset:(NSUInteger)offset API_AVAILABLE(macos(13.0), ios(16.0));
@end

#ifdef __cplusplus
}
#endif
