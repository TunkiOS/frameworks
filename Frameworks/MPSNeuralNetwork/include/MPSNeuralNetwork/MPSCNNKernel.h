#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSCore/MPSImage.h>
#import <MPSNeuralNetwork/MPSNeuralNetworkTypes.h>
#import <MPSNeuralNetwork/MPSNNGradientState.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNKernel : MPSKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@property (readwrite, nonatomic) MPSOffset offset;
@property (readwrite, nonatomic) MTLRegion clipRect;
@property (readwrite, nonatomic) NSUInteger destinationFeatureChannelOffset;
@property (readwrite, nonatomic) NSUInteger sourceFeatureChannelOffset;
@property (readwrite, nonatomic) NSUInteger sourceFeatureChannelMaxCount;
@property (readwrite, nonatomic) MPSImageEdgeMode edgeMode;
@property (readonly, nonatomic) NSUInteger kernelWidth;
@property (readonly, nonatomic) NSUInteger kernelHeight;
@property (readonly, nonatomic) NSUInteger strideInPixelsX;
@property (readonly, nonatomic) NSUInteger strideInPixelsY;
@property (readonly, nonatomic) NSUInteger dilationRateX;
@property (readonly, nonatomic) NSUInteger dilationRateY;
@property (readonly, nonatomic) BOOL isBackwards API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
@property (readonly, nonatomic) BOOL isStateModified API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, retain, nonatomic, nonnull) id<MPSNNPadding> padding API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
@property (readwrite, retain, nonatomic, nonnull) id<MPSImageAllocator> destinationImageAllocator API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:sourceImage:destinationImage:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationState:(MPSState * _Nonnull)destinationState destinationImage:(MPSImage * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encode(commandBuffer:sourceImage:destinationState:destinationImage:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationImages:(MPSImageBatch * _Nonnull)destinationImages API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:destinationImages:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationStates:(MPSStateBatch * _Nullable)destinationStates destinationImages:(MPSImageBatch * _Nonnull)destinationImages API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:destinationStates:destinationImages:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("encode(commandBuffer:sourceImage:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encode(commandBuffer:sourceImage:destinationState:destinationStateIsTemporary:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outStates destinationStateIsTemporary:(BOOL)isTemporary API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:destinationStates:destinationStateIsTemporary:)")));
- (MPSState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("resultState(sourceImage:sourceStates:destinationImage:)"))) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSStateBatch * _Nullable)resultStateBatchForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage __attribute__((swift_name("resultStateBatch(sourceImage:sourceStates:destinationImage:)"))) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("temporaryResultState(commandBuffer:sourceImage:sourceStates:destinationImage:)")));
- (MPSStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("temporaryResultStateBatch(commandBuffer:sourceImage:sourceStates:destinationImage:)")));
- (BOOL)isResultStateReusedAcrossBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (BOOL)appendBatchBarrier API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) __attribute__((swift_name("destinationImageDescriptor(sourceImages:sourceStates:)")));
- (NSUInteger)encodingStorageSizeForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nullable)destinationImage API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encodingStorageSize(sourceImage:sourceStates:destinationImage:)")));
- (NSUInteger)batchEncodingStorageSizeForSourceImage:(MPSImageBatch * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nullable)destinationImage API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("batchEncodingStorageSize(sourceImage:sourceStates:destinationImage:)")));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNBinaryKernel : MPSKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@property (readwrite, nonatomic) MPSOffset primaryOffset;
@property (readwrite, nonatomic) MPSOffset secondaryOffset;
@property (readwrite, nonatomic) MTLRegion clipRect;
@property (readwrite, nonatomic) NSUInteger destinationFeatureChannelOffset;
@property (readwrite, nonatomic) NSUInteger primarySourceFeatureChannelOffset API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, nonatomic) NSUInteger secondarySourceFeatureChannelOffset API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, nonatomic) NSUInteger primarySourceFeatureChannelMaxCount;
@property (readwrite, nonatomic) NSUInteger secondarySourceFeatureChannelMaxCount;
@property (readwrite, nonatomic) MPSImageEdgeMode primaryEdgeMode;
@property (readwrite, nonatomic) MPSImageEdgeMode secondaryEdgeMode;
@property (readonly, nonatomic) NSUInteger primaryKernelWidth API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, nonatomic) NSUInteger primaryKernelHeight API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, nonatomic) NSUInteger secondaryKernelWidth API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, nonatomic) NSUInteger secondaryKernelHeight API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, nonatomic) NSUInteger primaryStrideInPixelsX API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, nonatomic) NSUInteger primaryStrideInPixelsY API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, nonatomic) NSUInteger secondaryStrideInPixelsX API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, nonatomic) NSUInteger secondaryStrideInPixelsY API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, nonatomic) NSUInteger primaryDilationRateX API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, nonatomic) NSUInteger primaryDilationRateY API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, nonatomic) NSUInteger secondaryDilationRateX API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, nonatomic) NSUInteger secondaryDilationRateY API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readonly, nonatomic) BOOL isBackwards;
@property (readonly, nonatomic) BOOL isStateModified API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, retain, nonatomic, nonnull) id<MPSNNPadding> padding;
@property (readwrite, retain, nonatomic, nonnull) id<MPSImageAllocator> destinationImageAllocator;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:primaryImage:secondaryImage:destinationImage:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImages secondaryImages:(MPSImageBatch * _Nonnull)secondaryImages destinationImages:(MPSImageBatch * _Nonnull)destinationImages API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encodeBatch(commandBuffer:primaryImages:secondaryImages:destinationImages:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage __attribute__((swift_name("encode(commandBuffer:primaryImage:secondaryImage:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImage secondaryImages:(MPSImageBatch * _Nonnull)secondaryImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("encodeBatch(commandBuffer:primaryImages:secondaryImages:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary __attribute__((swift_name("encode(commandBuffer:primaryImage:secondaryImage:destinationState:destinationStateIsTemporary:)"))) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImages secondaryImages:(MPSImageBatch * _Nonnull)secondaryImages destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary __attribute__((swift_name("encodeBatch(commandBuffer:primaryImages:secondaryImages:destinationStates:destinationStateIsTemporary:)"))) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSState * _Nullable)resultStateForPrimaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("resultState(primaryImage:secondaryImage:sourceStates:destinationImage:)"))) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSStateBatch * _Nullable)resultStateBatchForPrimaryImage:(MPSImageBatch * _Nonnull)primaryImage secondaryImage:(MPSImageBatch * _Nonnull)secondaryImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage __attribute__((swift_name("resultStateBatch(primaryImage:secondaryImage:sourceStates:destinationImage:)"))) API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("temporaryResultState(commandBuffer:primaryImage:secondaryImage:sourceStates:destinationImage:)")));
- (MPSStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImageBatch * _Nonnull)primaryImage secondaryImage:(MPSImageBatch * _Nonnull)secondaryImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3)) __attribute__((swift_name("temporaryResultStateBatch(commandBuffer:primaryImage:secondaryImage:sourceStates:destinationImage:)")));
- (BOOL)isResultStateReusedAcrossBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (BOOL)appendBatchBarrier API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates;
- (NSUInteger)encodingStorageSizeForPrimaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nullable)destinationImage API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encodingStorageSize(primaryImage:secondaryImage:sourceStates:destinationImage:)")));
- (NSUInteger)batchEncodingStorageSizeForPrimaryImage:(MPSImageBatch * _Nonnull)primaryImage secondaryImage:(MPSImageBatch * _Nonnull)secondaryImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nullable)destinationImage API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("batchEncodingStorageSize(primaryImage:secondaryImage:sourceStates:destinationImage:)")));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNGradientKernel : MPSCNNBinaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@property (readwrite, nonatomic) NSInteger kernelOffsetX;
@property (readwrite, nonatomic) NSInteger kernelOffsetY;
- (MPSImage * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage gradientState:(MPSState * _Nonnull)gradientState __attribute__((swift_name("encode(commandBuffer:sourceGradient:sourceImage:gradientState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage gradientState:(MPSState * _Nonnull)gradientState destinationGradient:(MPSImage * _Nonnull)destinationGradient __attribute__((swift_name("encode(commandBuffer:sourceGradient:sourceImage:gradientState:destinationGradient:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages gradientStates:(MPSStateBatch * _Nonnull)gradientStates __attribute__((swift_name("encodeBatch(commandBuffer:sourceGradients:sourceImages:gradientStates:)")));
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages gradientStates:(MPSStateBatch * _Nonnull)gradientStates destinationGradients:(MPSImageBatch * _Nonnull)destinationGradients __attribute__((swift_name("encodeBatch(commandBuffer:sourceGradients:sourceImages:gradientStates:destinationGradients:)")));
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNMultiaryKernel : MPSKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)sourceCount __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@property (readonly, nonatomic) NSUInteger sourceCount;
@property (readwrite, nonatomic) MTLRegion clipRect;
@property (readwrite, nonatomic) NSUInteger destinationFeatureChannelOffset;
@property (readonly, nonatomic) BOOL isBackwards;
@property (readonly, nonatomic) BOOL isStateModified;
@property (readwrite, retain, nonatomic, nonnull) id<MPSNNPadding> padding;
@property (readwrite, retain, nonatomic, nonnull) id<MPSImageAllocator> destinationImageAllocator;
- (MPSOffset)offsetAtIndex:(NSUInteger)index;
- (void)setOffset:(MPSOffset)offset atIndex:(NSUInteger)index;
- (NSUInteger)sourceFeatureChannelOffsetAtIndex:(NSUInteger)index;
- (void)setSourceFeatureChannelOffset:(NSUInteger)offset atIndex:(NSUInteger)index;
- (NSUInteger)sourceFeatureChannelMaxCountAtIndex:(NSUInteger)index;
- (void)setSourceFeatureChannelMaxCount:(NSUInteger)count atIndex:(NSUInteger)index;
- (MPSImageEdgeMode)edgeModeAtIndex:(NSUInteger)index;
- (void)setEdgeMode:(MPSImageEdgeMode)edgeMode atIndex:(NSUInteger)index;
- (NSUInteger)kernelWidthAtIndex:(NSUInteger)index;
- (void)setKernelWidth:(NSUInteger)width atIndex:(NSUInteger)index;
- (NSUInteger)kernelHeightAtIndex:(NSUInteger)index;
- (void)setKernelHeight:(NSUInteger)height atIndex:(NSUInteger)index;
- (NSUInteger)strideInPixelsXatIndex:(NSUInteger)index;
- (void)setStrideInPixelsX:(NSUInteger)stride atIndex:(NSUInteger)index;
- (NSUInteger)strideInPixelsYatIndex:(NSUInteger)index;
- (void)setStrideInPixelsY:(NSUInteger)stride atIndex:(NSUInteger)index;
- (NSUInteger)dilationRateXatIndex:(NSUInteger)index;
- (void)setDilationRateX:(NSUInteger)dilationRate atIndex:(NSUInteger)index;
- (NSUInteger)dilationRateYatIndex:(NSUInteger)index;
- (void)setDilationRateY:(NSUInteger)dilationRate atIndex:(NSUInteger)index;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:sourceImages:destinationImage:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImages destinationImages:(MPSImageBatch * _Nonnull)destinationImages __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:destinationImages:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages __attribute__((swift_name("encode(commandBuffer:sourceImages:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImageBatches __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary __attribute__((swift_name("encode(commandBuffer:sourceImages:destinationState:destinationStateIsTemporary:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImageBatches destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:destinationStates:destinationStateIsTemporary:)")));
- (BOOL)isResultStateReusedAcrossBatch;
- (BOOL)appendBatchBarrier;
- (MPSState * _Nullable)resultStateForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("resultState(sourceImages:sourceStates:destinationImage:)")));
- (MPSStateBatch * _Nullable)resultStateBatchForSourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage __attribute__((swift_name("resultStateBatch(sourceImages:sourceStates:destinationImage:)")));
- (MPSState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("temporaryResultState(commandBuffer:sourceImages:sourceStates:destinationImage:)")));
- (MPSStateBatch * _Nullable)temporaryResultStateBatchForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(NSArray<MPSImageBatch *> * _Nonnull)sourceImage sourceStates:(NSArray<MPSStateBatch *> * _Nullable)sourceStates destinationImage:(MPSImageBatch * _Nonnull)destinationImage __attribute__((swift_name("temporaryResultStateBatch(commandBuffer:sourceImages:sourceStates:destinationImage:)")));
- (MPSImageDescriptor * _Nonnull)destinationImageDescriptorForSourceImages:(NSArray<MPSImage *> * _Nonnull)sourceImages sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates __attribute__((swift_name("destinationImageDescriptor(sourceImages:sourceStates:)")));
@end

#ifdef __cplusplus
}
#endif
