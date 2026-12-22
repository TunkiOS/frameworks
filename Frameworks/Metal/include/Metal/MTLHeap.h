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

enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLHeapType : NSInteger {
    MTLHeapTypeAutomatic = 0,
    MTLHeapTypePlacement = 1,
    MTLHeapTypeSparse API_AVAILABLE(macos(11.0), macCatalyst(14.0), tvos(16.0)) = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(10.0))
@interface MTLHeapDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger size;
@property (readwrite, nonatomic) MTLStorageMode storageMode;
@property (readwrite, nonatomic) MTLCPUCacheMode cpuCacheMode;
@property (readwrite, nonatomic) MTLSparsePageSize sparsePageSize API_AVAILABLE(ios(16.0), macos(13.0));
@property (readwrite, nonatomic) MTLHazardTrackingMode hazardTrackingMode API_AVAILABLE(ios(13.0), macos(10.15));
@property (readwrite, nonatomic) MTLResourceOptions resourceOptions API_AVAILABLE(ios(13.0), macos(10.15));
@property (readwrite, nonatomic) MTLHeapType type API_AVAILABLE(ios(13.0), macos(10.15));
@property (readwrite, nonatomic) MTLSparsePageSize maxCompatiblePlacementSparsePageSize API_AVAILABLE(ios(26.0), macos(26.0));
@end

API_AVAILABLE(ios(10.0), macos(10.13))
@protocol MTLHeap <MTLAllocation>
@property (copy, atomic, nullable) NSString *label;
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly) MTLStorageMode storageMode;
@property (readonly) MTLCPUCacheMode cpuCacheMode;
@property (readonly) MTLHazardTrackingMode hazardTrackingMode API_AVAILABLE(ios(13.0), macos(10.15));
@property (readonly) MTLResourceOptions resourceOptions API_AVAILABLE(ios(13.0), macos(10.15));
@property (readonly) NSUInteger size;
@property (readonly) NSUInteger usedSize;
@property (readonly) NSUInteger currentAllocatedSize API_AVAILABLE(ios(11.0), macos(10.13));
- (NSUInteger)maxAvailableSizeWithAlignment:(NSUInteger)alignment;
- (nullable id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options;
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor;
- (MTLPurgeableState)setPurgeableState:(MTLPurgeableState)state;
@property (readonly) MTLHeapType type API_AVAILABLE(ios(13.0), macos(10.15));
- (nullable id<MTLBuffer>)newBufferWithLength:(NSUInteger)length options:(MTLResourceOptions)options offset:(NSUInteger)offset API_AVAILABLE(macos(10.15), ios(13.0));
- (nullable id<MTLTexture>)newTextureWithDescriptor:(nonnull MTLTextureDescriptor *)descriptor offset:(NSUInteger)offset API_AVAILABLE(macos(10.15), ios(13.0));
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithSize:(NSUInteger)size API_AVAILABLE(macos(13.0), ios(16.0));
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor API_AVAILABLE(macos(13.0), ios(16.0));
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithSize:(NSUInteger)size offset:(NSUInteger)offset API_AVAILABLE(macos(13.0), ios(16.0));
- (nullable id<MTLAccelerationStructure>)newAccelerationStructureWithDescriptor:(nonnull MTLAccelerationStructureDescriptor *)descriptor offset:(NSUInteger)offset API_AVAILABLE(macos(13.0), ios(16.0));
@end

#ifdef __cplusplus
}
#endif
