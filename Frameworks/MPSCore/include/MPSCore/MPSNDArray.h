#pragma once
#include <os/availability.h>
#import <MPSCore/MPSCoreTypes.h>
#import <Metal/MTLBuffer.h>
#import <simd/simd.h>

@class MPSMatrix;
@class MPSMatrixDescriptor;
@class MPSImage;
typedef NSArray<MPSImage *> MPSImageBatch;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayDescriptor : NSObject
@property (readwrite, nonatomic) MPSDataType dataType;
@property (readwrite, nonatomic) NSUInteger numberOfDimensions;
@property (readwrite, nonatomic) BOOL preferPackedRows API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), tvos(18.0), visionos(2.0));
- (NSUInteger)lengthOfDimension:(NSUInteger)dimensionIndex;
- (MPSDimensionSlice)sliceRangeForDimension:(NSUInteger)dimensionIndex;
- (void)sliceDimension:(NSUInteger)dimensionIndex withSubrange:(MPSDimensionSlice)subRange;
- (void)transposeDimension:(NSUInteger)dimensionIndex withDimension:(NSUInteger)dimensionIndex2;
- (void)permuteWithDimensionOrder:(NSUInteger * _Nonnull)dimensionOrder API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0));
- (vector_uchar16)dimensionOrder;
- (NSArray<NSNumber *> * _Nonnull)getShape API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0));
+ (nonnull instancetype)descriptorWithDataType:(MPSDataType)dataType dimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(NSUInteger * _Nonnull)dimensionSizes;
+ (nonnull instancetype)descriptorWithDataType:(MPSDataType)dataType shape:(NSArray<NSNumber *> * _Nonnull)shape;
+ (nonnull instancetype)descriptorWithDataType:(MPSDataType)dataType dimensionSizes:(NSUInteger)dimension0, ...;
- (void)reshapeWithDimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(NSUInteger * _Nonnull)dimensionSizes;
- (void)reshapeWithShape:(NSArray<NSNumber *> * _Nonnull)shape;
- (nonnull instancetype)init __attribute__((unavailable));
@end

@class MPSKernel;
@class MPSNDArray;

@protocol MPSNDArrayAllocator <NSObject, NSSecureCoding, NSCopying>
- (MPSNDArray * _Nonnull)arrayForCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf arrayDescriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor kernel:(MPSKernel * _Nonnull)kernel;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArray : NSObject
+ (nonnull id<MPSNDArrayAllocator>)defaultAllocator;
@property (copy, atomic, nullable) NSString *label;
@property (readonly, nonatomic) MPSDataType dataType;
@property (readonly, nonatomic) size_t dataTypeSize;
@property (readonly, nonatomic) NSUInteger numberOfDimensions;
- (NSUInteger)lengthOfDimension:(NSUInteger)dimensionIndex;
@property (readonly, retain, nonatomic, nonnull) id<MTLDevice> device;
- (MPSNDArrayDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device scalar:(double)value;
- (nonnull instancetype)initWithBuffer:(id<MTLBuffer> _Nonnull)buffer offset:(NSUInteger)offset descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0));
- (id<MTLBuffer> _Nullable)userBuffer API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0));
- (NSUInteger)resourceSize;
- (MPSNDArray * _Nullable)arrayViewWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor aliasing:(MPSAliasingStrategy)aliasing;
- (MPSNDArray * _Nullable)arrayViewWithDescriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0));
- (MPSNDArray * _Nullable)arrayViewWithShape:(MPSShape * _Nullable)shape strides:(MPSShape * _Nonnull)strides API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0));
- (MPSNDArray * _Nullable)arrayViewWithDimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(const NSUInteger * _Nonnull)dimensionSizes strides:(const NSUInteger * _Nonnull)dimStrides API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0));
@property (readonly, retain, nonatomic, nullable) MPSNDArray *parent;
- (void)exportDataWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf toBuffer:(id<MTLBuffer> _Nonnull)buffer destinationDataType:(MPSDataType)destinationDataType offset:(NSUInteger)offset rowStrides:(NSInteger * _Nullable)rowStrides;
- (void)importDataWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf fromBuffer:(id<MTLBuffer> _Nonnull)buffer sourceDataType:(MPSDataType)sourceDataType offset:(NSUInteger)offset rowStrides:(NSInteger * _Nullable)rowStrides;
- (void)exportDataWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf toImages:(MPSImageBatch * _Nonnull)images offset:(MPSImageCoordinate)offset;
- (void)importDataWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf fromImages:(MPSImageBatch * _Nonnull)images offset:(MPSImageCoordinate)offset;
- (void)readBytes:(void * _Nonnull)buffer strideBytes:(NSInteger * _Nullable)strideBytesPerDimension;
- (void)writeBytes:(void * _Nonnull)buffer strideBytes:(NSInteger * _Nullable)strideBytesPerDimension;
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSTemporaryNDArray : MPSNDArray
+ (nonnull id<MPSNDArrayAllocator>)defaultAllocator;
+ (nonnull instancetype)temporaryNDArrayWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device descriptor:(MPSNDArrayDescriptor * _Nonnull)descriptor __attribute__((unavailable));
@property (readwrite, nonatomic) NSUInteger readCount;
@end

#ifdef __cplusplus
}
#endif
