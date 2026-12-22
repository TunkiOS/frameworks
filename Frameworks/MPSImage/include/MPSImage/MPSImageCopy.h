#pragma once
#include <os/availability.h>
#import <MPSCore/MPSImage.h>
#import <MPSImage/MPSImageKernel.h>
#import <MPSMatrix/MPSMatrix.h>
#import <simd/simd.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSImageCopyToMatrix : MPSKernel
@property (readwrite, nonatomic) MTLOrigin destinationMatrixOrigin;
@property (readwrite, nonatomic) NSUInteger destinationMatrixBatchIndex;
@property (readonly, nonatomic) MPSDataLayout dataLayout;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataLayout:(MPSDataLayout)dataLayout __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(nonnull MPSImage *)sourceImage destinationMatrix:(nonnull MPSMatrix *)destinationMatrix __attribute__((swift_name("encode(commandBuffer:sourceImage:destinationMatrix:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(nonnull MPSImageBatch *)sourceImages destinationMatrix:(nonnull MPSMatrix *)destinationMatrix __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:destinationMatrix:)"))) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSMatrixCopyToImage : MPSKernel
@property (readwrite, nonatomic) MTLOrigin sourceMatrixOrigin;
@property (readwrite, nonatomic) NSUInteger sourceMatrixBatchIndex;
@property (readonly, nonatomic) MPSDataLayout dataLayout;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataLayout:(MPSDataLayout)dataLayout __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(nonnull MPSMatrix *)sourceMatrix destinationImage:(nonnull MPSImage *)destinationImage __attribute__((swift_name("encode(commandBuffer:sourceMatrix:destinationImage:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(nonnull MPSMatrix *)sourceMatrix destinationImages:(nonnull MPSImageBatch *)destinationImages __attribute__((swift_name("encodeBatch(commandBuffer:sourceMatrix:destinationImages:)"))) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
@end

#ifdef __cplusplus
}
#endif
