#pragma once
#include <os/availability.h>
#import <MPSNDArray/MPSNDArrayKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
@interface MPSNDArrayIdentity : MPSNDArrayUnaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSNDArray * _Nullable)reshapeWithCommandBuffer:(id<MTLCommandBuffer> _Nullable)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray shape:(MPSShape * _Nonnull)shape destinationArray:(MPSNDArray * _Nullable)destinationArray;
- (MPSNDArray * _Nullable)reshapeWithCommandBuffer:(id<MTLCommandBuffer> _Nullable)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray dimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(NSUInteger * _Nonnull)dimensionSizes destinationArray:(MPSNDArray * _Nullable)destinationArray;
- (MPSNDArray * _Nullable)reshapeWithCommandEncoder:(id<MTLComputeCommandEncoder> _Nullable)encoder commandBuffer:(id<MTLCommandBuffer> _Nullable)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray shape:(MPSShape * _Nonnull)shape destinationArray:(MPSNDArray * _Nullable)destinationArray;
- (MPSNDArray * _Nullable)reshapeWithCommandEncoder:(id<MTLComputeCommandEncoder> _Nullable)encoder commandBuffer:(id<MTLCommandBuffer> _Nullable)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray dimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(NSUInteger * _Nonnull)dimensionSizes destinationArray:(MPSNDArray * _Nullable)destinationArray;
- (nullable MPSNDArray *)reshapeWithSourceArray:(nonnull MPSNDArray *)sourceArray shape:(nonnull MPSShape *)shape API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0));
- (void)reshapeWithMTL4CommandEncoder:(nonnull id<MTL4ComputeCommandEncoder>)encoder sourceArray:(nonnull MPSNDArray *)sourceArray shape:(nonnull MPSShape *)shape destinationArray:(nonnull MPSNDArray *)destinationArray API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0));
- (void)reshapeWithMTL4CommandEncoder:(nonnull id<MTL4ComputeCommandEncoder>)encoder sourceArray:(nonnull MPSNDArray *)sourceArray dimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(nonnull NSUInteger *)dimensionSizes destinationArray:(nonnull MPSNDArray *)destinationArray API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0));
@end

#ifdef __cplusplus
}
#endif
