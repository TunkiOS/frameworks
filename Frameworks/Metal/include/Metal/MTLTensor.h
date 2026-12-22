#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLTypes.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLDataType.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLTensorDataType : NSInteger;
typedef enum MTLTensorDataType MTLTensorDataType;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLTensorDataType : NSInteger {
    MTLTensorDataTypeNone = MTLDataTypeNone,
    MTLTensorDataTypeFloat32 = MTLDataTypeFloat,
    MTLTensorDataTypeFloat16 = MTLDataTypeHalf,
    MTLTensorDataTypeBFloat16 = MTLDataTypeBFloat,
    MTLTensorDataTypeInt8 = MTLDataTypeChar,
    MTLTensorDataTypeUInt8 = MTLDataTypeUChar,
    MTLTensorDataTypeInt16 = MTLDataTypeShort,
    MTLTensorDataTypeUInt16 = MTLDataTypeUShort,
    MTLTensorDataTypeInt32 = MTLDataTypeInt,
    MTLTensorDataTypeUInt32 = MTLDataTypeUInt,
    MTLTensorDataTypeInt4 API_AVAILABLE(macos(26.4), ios(26.4)) = 143,
    MTLTensorDataTypeUInt4 API_AVAILABLE(macos(26.4), ios(26.4)) = 144,
    MTLTensorDataTypeMetalFloat8UE8M0 API_AVAILABLE(macos(27.0), ios(27.0)) = 145,
    MTLTensorDataTypeUInt2 API_AVAILABLE(macos(27.0), ios(27.0)) = 149,
    MTLTensorDataTypeInt2 API_AVAILABLE(macos(27.0), ios(27.0)) = 150,
    MTLTensorDataTypeMetalFloat8E5M2 API_AVAILABLE(macos(27.0), ios(27.0)) = 141,
    MTLTensorDataTypeMetalFloat8E4M3 API_AVAILABLE(macos(27.0), ios(27.0)) = 142,
    MTLTensorDataTypeMetalFloat4E2M1 API_AVAILABLE(macos(27.0), ios(27.0)) = 148
};

#define MTL_TENSOR_MAX_RANK 16

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLTensorExtents : NSObject <NSCopying>
- (nullable instancetype)initWithRank:(NSUInteger)rank values:(nullable const NSInteger *)values;
@property (readonly) NSUInteger rank;
- (NSInteger)extentAtDimensionIndex:(NSUInteger)dimensionIndex;
@end

@protocol MTLBuffer;
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLTensorDomain API_AVAILABLE(macos(26.0), ios(26.0));
enum __attribute__((enum_extensibility(open))) MTLTensorError : NSInteger;
typedef enum MTLTensorError MTLTensorError;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLTensorError : NSInteger {
    MTLTensorErrorNone = 0,
    MTLTensorErrorInternalError = 1,
    MTLTensorErrorInvalidDescriptor = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLTensorUsage : NSUInteger;
typedef enum MTLTensorUsage MTLTensorUsage;

enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLTensorUsage : NSUInteger {
    MTLTensorUsageCompute = 1 << 0,
    MTLTensorUsageRender = 1 << 1,
    MTLTensorUsageMachineLearning = 1 << 2
};
enum __attribute__((enum_extensibility(open))) MTLTensorPlaneType : NSInteger;
typedef enum MTLTensorPlaneType MTLTensorPlaneType;

enum API_AVAILABLE(macos(27.0), ios(27.0)) MTLTensorPlaneType : NSInteger {
    MTLTensorPlaneTypeData = 0,
    MTLTensorPlaneTypeScales = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0))
@interface MTLTensorAuxiliaryPlaneDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MTLTensorDataType dataType;
@property (readwrite, copy, nonatomic) MTLTensorExtents * _Nonnull blockFactors;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0))
@interface MTLTensorAuxiliaryPlaneDescriptorMap : NSObject <NSCopying>
- (void)setDescriptor:(nonnull MTLTensorAuxiliaryPlaneDescriptor *)descriptor forPlane:(MTLTensorPlaneType)plane;
- (nullable MTLTensorAuxiliaryPlaneDescriptor *)descriptorForPlane:(MTLTensorPlaneType)plane;
- (void)reset;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLTensorDescriptor : NSObject <NSCopying>
@property (readwrite, copy, nonatomic) MTLTensorExtents * _Nonnull dimensions;
@property (readwrite, copy, nonatomic, nullable) MTLTensorExtents *strides;
@property (readwrite, nonatomic) MTLTensorDataType dataType;
@property (readwrite, nonatomic) MTLTensorUsage usage;
@property (retain, nonatomic, nullable) MTLTensorAuxiliaryPlaneDescriptorMap *auxiliaryPlanes API_AVAILABLE(ios(27.0), macos(27.0));
@property (readwrite, nonatomic) MTLResourceOptions resourceOptions;
@property (readwrite, nonatomic) MTLCPUCacheMode cpuCacheMode;
@property (readwrite, nonatomic) MTLStorageMode storageMode;
@property (readwrite, nonatomic) MTLHazardTrackingMode hazardTrackingMode;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0))
@interface MTLTensorBufferAttachments : NSObject <NSCopying>
- (void)setBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset forPlane:(MTLTensorPlaneType)plane;
- (nullable id<MTLBuffer>)bufferForPlane:(MTLTensorPlaneType)plane;
- (NSUInteger)offsetForPlane:(MTLTensorPlaneType)plane;
- (void)reset;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0))
@protocol MTLTensorAuxiliaryPlane <NSObject>
@property (readonly) MTLTensorDataType dataType;
@property (readonly) MTLTensorExtents * _Nonnull blockFactors;
@property (readonly, nullable) id<MTLBuffer> buffer;
@property (readonly) NSUInteger bufferOffset;
@property (readonly) MTLTensorPlaneType planeType;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTLTensor <MTLResource>
@property (readonly) MTLResourceID gpuResourceID;
@property (readonly, nullable) id<MTLBuffer> buffer;
@property (readonly) NSUInteger bufferOffset;
@property (readonly, nullable) MTLTensorExtents *strides;
@property (readonly) MTLTensorExtents * _Nonnull dimensions;
@property (readonly) MTLTensorDataType dataType;
@property (readonly) MTLTensorUsage usage;
@property (readonly) NSArray<id<MTLTensorAuxiliaryPlane>> * _Nonnull auxiliaryPlanes API_AVAILABLE(ios(27.0), macos(27.0));
- (void)replaceSliceOrigin:(nonnull MTLTensorExtents *)sliceOrigin sliceDimensions:(nonnull MTLTensorExtents *)sliceDimensions withBytes:(nonnull const void *)bytes strides:(nonnull MTLTensorExtents *)strides;
- (void)getBytes:(nonnull void *)bytes strides:(nonnull MTLTensorExtents *)strides fromSliceOrigin:(nonnull MTLTensorExtents *)sliceOrigin sliceDimensions:(nonnull MTLTensorExtents *)sliceDimensions;
- (void)getBytes:(nonnull void *)bytes strides:(nonnull MTLTensorExtents *)strides fromSliceOrigin:(nonnull MTLTensorExtents *)sliceOrigin sliceDimensions:(nonnull MTLTensorExtents *)sliceDimensions plane:(MTLTensorPlaneType)plane API_AVAILABLE(macos(27.0), ios(27.0));
- (void)replaceSliceOrigin:(nonnull MTLTensorExtents *)sliceOrigin sliceDimensions:(nonnull MTLTensorExtents *)sliceDimensions plane:(MTLTensorPlaneType)plane withBytes:(nonnull const void *)bytes strides:(nonnull MTLTensorExtents *)strides API_AVAILABLE(macos(27.0), ios(27.0));
@end

#ifdef __cplusplus
}
#endif
