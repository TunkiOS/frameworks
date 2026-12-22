#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSMatrixDescriptor : NSObject
@property (readwrite, nonatomic) NSUInteger rows;
@property (readwrite, nonatomic) NSUInteger columns;
@property (readonly, nonatomic) NSUInteger matrices API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
@property (readwrite, nonatomic) MPSDataType dataType;
@property (readwrite, nonatomic) NSUInteger rowBytes;
@property (readonly, nonatomic) NSUInteger matrixBytes API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
+ (instancetype _Nonnull)matrixDescriptorWithDimensions:(NSUInteger)rows columns:(NSUInteger)columns rowBytes:(NSUInteger)rowBytes dataType:(MPSDataType)dataType API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macCatalyst);
+ (instancetype _Nonnull)matrixDescriptorWithRows:(NSUInteger)rows columns:(NSUInteger)columns rowBytes:(NSUInteger)rowBytes dataType:(MPSDataType)dataType API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
+ (instancetype _Nonnull)matrixDescriptorWithRows:(NSUInteger)rows columns:(NSUInteger)columns matrices:(NSUInteger)matrices rowBytes:(NSUInteger)rowBytes matrixBytes:(NSUInteger)matrixBytes dataType:(MPSDataType)dataType API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
+ (size_t)rowBytesFromColumns:(NSUInteger)columns dataType:(MPSDataType)dataType API_DEPRECATED("No longer supported.", ios(10.0, 11.0), tvos(10.0, 11.0)) API_UNAVAILABLE(macCatalyst);
+ (size_t)rowBytesForColumns:(NSUInteger)columns dataType:(MPSDataType)dataType API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
@end

#else
int (size_t);
int (size_t);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSVectorDescriptor : NSObject
@property (readwrite, nonatomic) NSUInteger length;
@property (readonly, nonatomic) NSUInteger vectors;
@property (readwrite, nonatomic) MPSDataType dataType;
@property (readonly, nonatomic) NSUInteger vectorBytes;
+ (instancetype _Nonnull)vectorDescriptorWithLength:(NSUInteger)length dataType:(MPSDataType)dataType;
+ (instancetype _Nonnull)vectorDescriptorWithLength:(NSUInteger)length vectors:(NSUInteger)vectors vectorBytes:(NSUInteger)vectorBytes dataType:(MPSDataType)dataType;
+ (size_t)vectorBytesForLength:(NSUInteger)length dataType:(MPSDataType)dataType;
@end

#else
int (size_t);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSMatrix : NSObject
@property (readonly, retain, nonatomic, nonnull) id<MTLDevice> device;
@property (readonly, nonatomic) NSUInteger rows;
@property (readonly, nonatomic) NSUInteger columns;
@property (readonly, nonatomic) NSUInteger matrices API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
@property (readonly, nonatomic) MPSDataType dataType;
@property (readonly, nonatomic) NSUInteger rowBytes;
@property (readonly, nonatomic) NSUInteger matrixBytes API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
@property (readonly, nonatomic) NSUInteger offset API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0));
@property (readonly, nonatomic, nonnull) id<MTLBuffer> data;
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer descriptor:(nonnull MPSMatrixDescriptor *)descriptor;
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset descriptor:(nonnull MPSMatrixDescriptor *)descriptor API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device descriptor:(MPSMatrixDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)init __attribute__((unavailable));
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (NSUInteger)resourceSize API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@end

#else
int (nonnull);
int (nonnull);
int (nonnull);
int (nonnull);
int (NSUInteger);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSVector : NSObject
@property (readonly, retain, nonatomic, nonnull) id<MTLDevice> device;
@property (readonly, nonatomic) NSUInteger length;
@property (readonly, nonatomic) NSUInteger vectors;
@property (readonly, nonatomic) MPSDataType dataType;
@property (readonly, nonatomic) NSUInteger vectorBytes;
@property (readonly, nonatomic) NSUInteger offset API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0));
@property (readonly, nonatomic, nonnull) id<MTLBuffer> data;
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer descriptor:(nonnull MPSVectorDescriptor *)descriptor;
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer offset:(NSUInteger)offset descriptor:(nonnull MPSVectorDescriptor *)descriptor API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device descriptor:(MPSVectorDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)synchronizeOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (NSUInteger)resourceSize API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@end

#else
int (nonnull);
int (nonnull);
int (nonnull);
int (nonnull);
int (NSUInteger);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSTemporaryMatrix : MPSMatrix
+ (nonnull instancetype)temporaryMatrixWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer matrixDescriptor:(nonnull MPSMatrixDescriptor *)matrixDescriptor;
+ (void)prefetchStorageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer matrixDescriptorList:(NSArray<MPSMatrixDescriptor *> * _Nonnull)descriptorList;
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer descriptor:(nonnull MPSMatrixDescriptor *)descriptor __attribute__((unavailable));
@property (readwrite, nonatomic) NSUInteger readCount;
@end

#else
int (nonnull);
#endif
#ifdef __OBJC__

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSTemporaryVector : MPSVector
+ (nonnull instancetype)temporaryVectorWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer descriptor:(nonnull MPSVectorDescriptor *)descriptor;
+ (void)prefetchStorageWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer descriptorList:(NSArray<MPSVectorDescriptor *> * _Nonnull)descriptorList;
- (nonnull instancetype)initWithBuffer:(nonnull id<MTLBuffer>)buffer descriptor:(nonnull MPSVectorDescriptor *)descriptor __attribute__((unavailable));
@property (readwrite, nonatomic) NSUInteger readCount;
@end

#else
int (nonnull);
#endif

#ifdef __cplusplus
}
#endif
