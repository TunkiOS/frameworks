#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>
#import <MPSNeuralNetwork/MPSCNNNormalizationWeights.h>
#import <MPSNeuralNetwork/MPSCNNNeuron.h>
#import <MPSCore/MPSState.h>

@class MPSNNFilterNode;
@class MPSState;
@class MPSCNNBatchNormalization;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNBatchNormalizationState : MPSNNGradientState
@property (readonly, retain, nonatomic, nonnull) MPSCNNBatchNormalization *batchNormalization;
- (nonnull instancetype)initWithResource:(id<MTLResource> _Nullable)resource __attribute__((unavailable));
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf bufferSize:(size_t)bufferSize __attribute__((unavailable));
+ (instancetype _Nonnull)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf textureDescriptor:(MTLTextureDescriptor * _Nonnull)descriptor __attribute__((unavailable));
- (void)reset;
- (nullable id<MTLBuffer>)gamma;
- (nullable id<MTLBuffer>)beta;
- (nullable id<MTLBuffer>)mean;
- (nullable id<MTLBuffer>)variance;
- (nullable id<MTLBuffer>)gradientForGamma;
- (nullable id<MTLBuffer>)gradientForBeta;
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSCNNNormalizationMeanAndVarianceState : MPSState
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull mean;
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull variance;
- (nonnull instancetype)initWithMean:(id<MTLBuffer> _Nonnull)mean variance:(id<MTLBuffer> _Nonnull)variance;
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer numberOfFeatureChannels:(NSUInteger)numberOfFeatureChannels;
@end

API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3))
@protocol MPSCNNBatchNormalizationDataSource <NSObject, NSCopying>
- (NSUInteger)numberOfFeatureChannels;
- (float * _Nullable)gamma;
- (float * _Nullable)beta;
- (float * _Nullable)mean;
- (float * _Nullable)variance;
- (BOOL)load;
- (void)purge;
- (NSString * _Nullable)label;
@optional
- (MPSCNNNormalizationGammaAndBetaState * _Nullable)updateGammaAndBetaWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState;
- (MPSCNNNormalizationMeanAndVarianceState * _Nullable)updateMeanAndVarianceWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (BOOL)updateGammaAndBetaWithBatchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState;
- (BOOL)updateMeanAndVarianceWithBatchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (float)epsilon;
- (void)encodeWithCoder:(NSCoder * _Nonnull)aCoder;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder;
@property (readonly, class) BOOL supportsSecureCoding;
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNBatchNormalization : MPSCNNKernel
@property (readonly, nonatomic) NSUInteger numberOfFeatureChannels;
@property (readwrite, nonatomic) float epsilon;
@property (readonly, retain, nonatomic, nonnull) id<MPSCNNBatchNormalizationDataSource> dataSource;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataSource:(nonnull id<MPSCNNBatchNormalizationDataSource>)dataSource;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataSource:(nonnull id<MPSCNNBatchNormalizationDataSource>)dataSource fusedNeuronDescriptor:(MPSNNNeuronDescriptor * _Nullable)fusedNeuronDescriptor __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState destinationImage:(MPSImage * _Nonnull)destinationImage;
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState destinationImages:(MPSImageBatch * _Nonnull)destinationImages;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationState:(MPSState * _Nonnull)destinationState destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((unavailable));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationState:(MPSState * _Nullable * _Nonnull)outState destinationStateIsTemporary:(BOOL)isTemporary __attribute__((unavailable));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationStates:(MPSStateBatch * _Nullable)destinationStates destinationImages:(MPSImageBatch * _Nonnull)destinationImages __attribute__((unavailable));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationStates:(MPSStateBatch * _Nullable * _Nonnull)outStates destinationStateIsTemporary:(BOOL)isTemporary __attribute__((unavailable));
- (MPSCNNBatchNormalizationState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage;
- (MPSCNNBatchNormalizationState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage;
- (void)reloadDataSource:(id<MPSCNNBatchNormalizationDataSource> _Nonnull)dataSource API_DEPRECATED("No longer supported.", macos(10.13.4, 10.14), ios(11.3, 12.0), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
- (void)reloadGammaAndBetaFromDataSource API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (void)reloadMeanAndVarianceFromDataSource API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (void)reloadGammaAndBetaWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer gammaAndBetaState:(MPSCNNNormalizationGammaAndBetaState * _Nonnull)gammaAndBetaState;
- (void)reloadMeanAndVarianceWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer meanAndVarianceState:(MPSCNNNormalizationMeanAndVarianceState * _Nonnull)meanAndVarianceState API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNBatchNormalizationStatistics : MPSCNNKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState;
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages destinationImages:(MPSImageBatch * _Nonnull)destinationImages __attribute__((unavailable));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((unavailable));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage __attribute__((unavailable));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNBatchNormalizationGradient : MPSCNNGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device fusedNeuronDescriptor:(MPSNNNeuronDescriptor * _Nullable)fusedNeuronDescriptor __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState destinationGradient:(MPSImage * _Nonnull)destinationGradient;
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState destinationGradients:(MPSImageBatch * _Nonnull)destinationGradients;
- (MPSImage * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState;
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((unavailable));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImages secondaryImages:(MPSImageBatch * _Nonnull)secondaryImages destinationImages:(MPSImageBatch * _Nonnull)destinationImages __attribute__((unavailable));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImage:(MPSImage * _Nonnull)primaryImage secondaryImage:(MPSImage * _Nonnull)secondaryImage __attribute__((unavailable));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer primaryImages:(MPSImageBatch * _Nonnull)primaryImage secondaryImages:(MPSImageBatch * _Nonnull)secondaryImage __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNBatchNormalizationStatisticsGradient : MPSCNNGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device fusedNeuronDescriptor:(MPSNNNeuronDescriptor * _Nullable)fusedNeuronDescriptor __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState;
- (MPSImage * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage gradientState:(MPSState * _Nonnull)gradientState __attribute__((unavailable));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradient:(MPSImage * _Nonnull)sourceGradient sourceImage:(MPSImage * _Nonnull)sourceImage gradientState:(MPSState * _Nonnull)gradientState destinationGradient:(MPSImage * _Nonnull)destinationGradient __attribute__((unavailable));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages gradientStates:(MPSStateBatch * _Nonnull)gradientStates __attribute__((unavailable));
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages gradientStates:(MPSStateBatch * _Nonnull)gradientStates destinationGradients:(MPSImageBatch * _Nonnull)destinationGradients __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
