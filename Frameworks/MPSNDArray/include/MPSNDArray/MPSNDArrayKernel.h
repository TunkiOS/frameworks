#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSCore/MPSNDArray.h>
#import <MPSCore/MPSState.h>
#import <MPSNDArray/MPSNDArrayTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayMultiaryBase : MPSKernel
- (MPSNDArrayOffsets)offsetsAtSourceIndex:(NSUInteger)sourceIndex API_DEPRECATED("No longer supported.", macos(10.15, 11.0), ios(13.0, 14.0), tvos(13.0, 14.0));
- (MPSImageEdgeMode)edgeModeAtSourceIndex:(NSUInteger)sourceIndex API_DEPRECATED("No longer supported.", macos(10.15, 11.0), ios(13.0, 14.0), tvos(13.0, 14.0));
- (MPSNDArraySizes)kernelSizesForSourceIndex:(NSUInteger)sourceIndex API_DEPRECATED("No longer supported.", macos(10.15, 11.0), ios(13.0, 14.0), tvos(13.0, 14.0));
- (MPSNDArrayOffsets)stridesForSourceIndex:(NSUInteger)sourceIndex API_DEPRECATED("No longer supported.", macos(10.15, 11.0), ios(13.0, 14.0), tvos(13.0, 14.0));
- (MPSNDArraySizes)dilationRatesForSourceIndex:(NSUInteger)sourceIndex API_DEPRECATED("No longer supported.", macos(10.15, 11.0), ios(13.0, 14.0), tvos(13.0, 14.0));
@property (readwrite, retain, nonatomic, nonnull) id<MPSNDArrayAllocator> destinationArrayAllocator;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder;
- (nonnull instancetype)copyWithZone:(NSZone * _Nullable)zone device:(nullable id<MTLDevice>)device;
- (MPSState * _Nullable)resultStateForSourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationArray:(MPSNDArray * _Nonnull)destinationArray;
- (MPSNDArrayDescriptor * _Nonnull)destinationArrayDescriptorForSourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sources sourceState:(MPSState * _Nullable)state;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayMultiaryKernel : MPSNDArrayMultiaryBase
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays destinationArray:(MPSNDArray * _Nonnull)destination;
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays resultState:(MPSState * _Nullable * _Nullable)outGradientState outputStateIsTemporary:(BOOL)outputStateIsTemporary;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays resultState:(MPSState * _Nullable)outGradientState destinationArray:(MPSNDArray * _Nonnull)destination;
- (void)encodeToCommandEncoder:(id<MTLComputeCommandEncoder> _Nullable)encoder commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceArrays:(nonnull NSArray<MPSNDArray *> *)sourceArrays destinationArray:(nonnull MPSNDArray *)destination API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0));
- (void)encodeWithMTL4CommandEncoder:(nonnull id<MTL4ComputeCommandEncoder>)encoder sourceArrays:(nonnull NSArray<MPSNDArray *> *)sourceArrays destinationArray:(nonnull MPSNDArray *)destination API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0));
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayMultiaryGradientKernel : MPSNDArrayMultiaryBase
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count __attribute__((unavailable));
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count sourceGradientIndex:(NSUInteger)sourceGradientIndex __attribute__((objc_designated_initializer));
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sources sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sources sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state destinationArray:(MPSNDArray * _Nonnull)destination;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayUnaryKernel : MPSNDArrayMultiaryKernel
@property (readonly, nonatomic) MPSNDArrayOffsets offsets API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSImageEdgeMode edgeMode API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArraySizes kernelSizes API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArrayOffsets strides API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArraySizes dilationRates API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count __attribute__((unavailable));
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray destinationArray:(MPSNDArray * _Nonnull)destination;
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray resultState:(MPSState * _Nullable * _Nullable)outGradientState outputStateIsTemporary:(BOOL)outputStateIsTemporary;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray resultState:(MPSState * _Nullable)outGradientState destinationArray:(MPSNDArray * _Nonnull)destination;
- (void)encodeWithMTL4CommandEncoder:(nonnull id<MTL4ComputeCommandEncoder>)encoder sourceArray:(nonnull MPSNDArray *)sourceArray destinationArray:(nonnull MPSNDArray *)destination API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0));
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayUnaryGradientKernel : MPSNDArrayMultiaryGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count sourceGradientIndex:(NSUInteger)sourceGradientIndex __attribute__((unavailable));
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state destinationArray:(MPSNDArray * _Nonnull)destination;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNDArrayBinaryKernel : MPSNDArrayMultiaryKernel
@property (readonly, nonatomic) MPSNDArrayOffsets primaryOffsets API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSImageEdgeMode primaryEdgeMode API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArraySizes primaryKernelSizes API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArrayOffsets primaryStrides API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArraySizes primaryDilationRates API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArrayOffsets secondaryOffsets API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSImageEdgeMode secondaryEdgeMode API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArraySizes secondaryKernelSizes API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArrayOffsets secondaryStrides API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
@property (readonly, nonatomic) MPSNDArraySizes secondaryDilationRates API_DEPRECATED("No longer supported.", ios(13.0, 14.0), macos(10.15, 11.0), tvos(13.0, 14.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count __attribute__((unavailable));
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray destinationArray:(MPSNDArray * _Nonnull)destination;
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray resultState:(MPSState * _Nullable * _Nullable)outGradientState outputStateIsTemporary:(BOOL)outputStateIsTemporary;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray resultState:(MPSState * _Nullable)outGradientState destinationArray:(MPSNDArray * _Nonnull)destination;
@end

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSNDArrayBinaryPrimaryGradientKernel : MPSNDArrayMultiaryGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count sourceGradientIndex:(NSUInteger)sourceGradientIndex __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state destinationArray:(MPSNDArray * _Nonnull)destination;
@end

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSNDArrayBinarySecondaryGradientKernel : MPSNDArrayMultiaryGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count sourceGradientIndex:(NSUInteger)sourceGradientIndex __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state;
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state destinationArray:(MPSNDArray * _Nonnull)destination;
@end

#ifdef __cplusplus
}
#endif
