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

/// What a tensor is made of.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLTensorDataType : NSInteger {
    /// Nothing.
    MTLTensorDataTypeNone = MTLDataTypeNone,
    /// The type Float32.
    MTLTensorDataTypeFloat32 = MTLDataTypeFloat,
    /// The type Float16.
    MTLTensorDataTypeFloat16 = MTLDataTypeHalf,
    /// The type BFloat16.
    MTLTensorDataTypeBFloat16 = MTLDataTypeBFloat,
    /// The type Int8.
    MTLTensorDataTypeInt8 = MTLDataTypeChar,
    /// The type UInt8.
    MTLTensorDataTypeUInt8 = MTLDataTypeUChar,
    /// The type Int16.
    MTLTensorDataTypeInt16 = MTLDataTypeShort,
    /// 16 bits without a sign.
    MTLTensorDataTypeUInt16 = MTLDataTypeUShort,
    /// The type Int32.
    MTLTensorDataTypeInt32 = MTLDataTypeInt,
    /// 32 bits without a sign.
    MTLTensorDataTypeUInt32 = MTLDataTypeUInt,
    /// The type Int4.
    MTLTensorDataTypeInt4 API_AVAILABLE(macos(26.4), ios(26.4)) = 143,
    /// The type UInt4.
    MTLTensorDataTypeUInt4 API_AVAILABLE(macos(26.4), ios(26.4)) = 144,
    /// The type MetalFloat8UE8M0.
    MTLTensorDataTypeMetalFloat8UE8M0 API_AVAILABLE(macos(27.0), ios(27.0)) = 145,
    /// The type UInt2.
    MTLTensorDataTypeUInt2 API_AVAILABLE(macos(27.0), ios(27.0)) = 149,
    /// The type Int2.
    MTLTensorDataTypeInt2 API_AVAILABLE(macos(27.0), ios(27.0)) = 150,
    /// The type MetalFloat8E5M2.
    MTLTensorDataTypeMetalFloat8E5M2 API_AVAILABLE(macos(27.0), ios(27.0)) = 141,
    /// The type MetalFloat8E4M3.
    MTLTensorDataTypeMetalFloat8E4M3 API_AVAILABLE(macos(27.0), ios(27.0)) = 142,
    /// The type MetalFloat4E2M1.
    MTLTensorDataTypeMetalFloat4E2M1 API_AVAILABLE(macos(27.0), ios(27.0)) = 148
};

#define MTL_TENSOR_MAX_RANK 16

/// How large a tensor is in each dimension.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLTensorExtents : NSObject <NSCopying>
/// Makes one.
- (nullable instancetype)initWithRank:(NSUInteger)rank values:(nullable const NSInteger *)values;
/// The rank.
@property (readonly) NSUInteger rank;
/// How large a dimension is, or -1.
- (NSInteger)extentAtDimensionIndex:(NSUInteger)dimensionIndex;
@end

@protocol MTLBuffer;
/// The domain of errors: tensor.
__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull MTLTensorDomain API_AVAILABLE(macos(26.0), ios(26.0));
enum __attribute__((enum_extensibility(open))) MTLTensorError : NSInteger;
typedef enum MTLTensorError MTLTensorError;

/// What can go wrong with a tensor.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLTensorError : NSInteger {
    /// Nothing.
    MTLTensorErrorNone = 0,
    /// Something went wrong inside.
    MTLTensorErrorInternalError = 1,
    /// The description makes no sense.
    MTLTensorErrorInvalidDescriptor = 2
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLTensorUsage : NSUInteger;
typedef enum MTLTensorUsage MTLTensorUsage;

/// What uses a tensor.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLTensorUsage : NSUInteger {
    /// Compute.
    MTLTensorUsageCompute = 1 << 0,
    /// Render.
    MTLTensorUsageRender = 1 << 1,
    /// Machine learning.
    MTLTensorUsageMachineLearning = 1 << 2
};
enum __attribute__((enum_extensibility(open))) MTLTensorPlaneType : NSInteger;
typedef enum MTLTensorPlaneType MTLTensorPlaneType;

/// What a plane of a tensor has.
enum API_AVAILABLE(macos(27.0), ios(27.0)) MTLTensorPlaneType : NSInteger {
    /// Data.
    MTLTensorPlaneTypeData = 0,
    /// Scales.
    MTLTensorPlaneTypeScales = 1
};

/// Describes a further plane of a tensor.
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0))
@interface MTLTensorAuxiliaryPlaneDescriptor : NSObject <NSCopying>
/// The data type.
@property (readwrite, nonatomic) MTLTensorDataType dataType;
/// The block factors.
@property (readwrite, copy, nonatomic) MTLTensorExtents * _Nonnull blockFactors;
@end

/// Such descriptions, by plane.
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0))
@interface MTLTensorAuxiliaryPlaneDescriptorMap : NSObject <NSCopying>
/// Sets the description of a plane.
- (void)setDescriptor:(nonnull MTLTensorAuxiliaryPlaneDescriptor *)descriptor forPlane:(MTLTensorPlaneType)plane;
/// The description of a plane.
- (nullable MTLTensorAuxiliaryPlaneDescriptor *)descriptorForPlane:(MTLTensorPlaneType)plane;
/// Makes everything as it was at first.
- (void)reset;
@end

/// Describes a tensor.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLTensorDescriptor : NSObject <NSCopying>
/// The dimensions.
@property (readwrite, copy, nonatomic) MTLTensorExtents * _Nonnull dimensions;
/// The strides.
@property (readwrite, copy, nonatomic, nullable) MTLTensorExtents *strides;
/// The data type.
@property (readwrite, nonatomic) MTLTensorDataType dataType;
/// The usage.
@property (readwrite, nonatomic) MTLTensorUsage usage;
/// The auxiliary planes.
@property (retain, nonatomic, nullable) MTLTensorAuxiliaryPlaneDescriptorMap *auxiliaryPlanes API_AVAILABLE(ios(27.0), macos(27.0));
/// The resource options.
@property (readwrite, nonatomic) MTLResourceOptions resourceOptions;
/// The cpu cache mode.
@property (readwrite, nonatomic) MTLCPUCacheMode cpuCacheMode;
/// The storage mode.
@property (readwrite, nonatomic) MTLStorageMode storageMode;
/// The hazard tracking mode.
@property (readwrite, nonatomic) MTLHazardTrackingMode hazardTrackingMode;
@end

/// The buffers that a tensor uses.
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), ios(27.0))
@interface MTLTensorBufferAttachments : NSObject <NSCopying>
/// Sets the buffer of a plane.
- (void)setBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset forPlane:(MTLTensorPlaneType)plane;
/// The buffer of a plane.
- (nullable id<MTLBuffer>)bufferForPlane:(MTLTensorPlaneType)plane;
/// Where in its buffer a plane is.
- (NSUInteger)offsetForPlane:(MTLTensorPlaneType)plane;
/// Makes everything as it was at first.
- (void)reset;
@end

/// A further plane of a tensor.
__attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0))
@protocol MTLTensorAuxiliaryPlane <NSObject>
/// The data type.
@property (readonly) MTLTensorDataType dataType;
/// The block factors.
@property (readonly) MTLTensorExtents * _Nonnull blockFactors;
/// The buffer.
@property (readonly, nullable) id<MTLBuffer> buffer;
/// Where it starts, in bytes: buffer.
@property (readonly) NSUInteger bufferOffset;
/// The plane type.
@property (readonly) MTLTensorPlaneType planeType;
@end

/// Numbers in any number of dimensions.
__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), macos(26.0))
@protocol MTLTensor <MTLResource>
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID;
/// The buffer.
@property (readonly, nullable) id<MTLBuffer> buffer;
/// Where it starts, in bytes: buffer.
@property (readonly) NSUInteger bufferOffset;
/// The strides.
@property (readonly, nullable) MTLTensorExtents *strides;
/// The dimensions.
@property (readonly) MTLTensorExtents * _Nonnull dimensions;
/// The data type.
@property (readonly) MTLTensorDataType dataType;
/// The usage.
@property (readonly) MTLTensorUsage usage;
/// The auxiliary planes.
@property (readonly) NSArray<id<MTLTensorAuxiliaryPlane>> * _Nonnull auxiliaryPlanes API_AVAILABLE(ios(27.0), macos(27.0));
/// Copies data into it.
- (void)replaceSliceOrigin:(nonnull MTLTensorExtents *)sliceOrigin sliceDimensions:(nonnull MTLTensorExtents *)sliceDimensions withBytes:(nonnull const void *)bytes strides:(nonnull MTLTensorExtents *)strides;
/// Copies data out of it.
- (void)getBytes:(nonnull void *)bytes strides:(nonnull MTLTensorExtents *)strides fromSliceOrigin:(nonnull MTLTensorExtents *)sliceOrigin sliceDimensions:(nonnull MTLTensorExtents *)sliceDimensions;
/// Copies data out of it.
- (void)getBytes:(nonnull void *)bytes strides:(nonnull MTLTensorExtents *)strides fromSliceOrigin:(nonnull MTLTensorExtents *)sliceOrigin sliceDimensions:(nonnull MTLTensorExtents *)sliceDimensions plane:(MTLTensorPlaneType)plane API_AVAILABLE(macos(27.0), ios(27.0));
/// Copies data into it.
- (void)replaceSliceOrigin:(nonnull MTLTensorExtents *)sliceOrigin sliceDimensions:(nonnull MTLTensorExtents *)sliceDimensions plane:(MTLTensorPlaneType)plane withBytes:(nonnull const void *)bytes strides:(nonnull MTLTensorExtents *)strides API_AVAILABLE(macos(27.0), ios(27.0));
@end

#ifdef __cplusplus
}
#endif
