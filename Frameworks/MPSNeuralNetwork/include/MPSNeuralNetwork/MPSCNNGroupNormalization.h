#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>
#import <MPSNeuralNetwork/MPSCNNNormalizationWeights.h>

@class MPSCNNGroupNormalization;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNGroupNormalizationGradientState : MPSNNGradientState
@property (readonly, retain, nonatomic, nonnull) MPSCNNGroupNormalization *groupNormalization;
@property (readonly, nonatomic) id<MTLBuffer> _Nullable gamma;
@property (readonly, nonatomic) id<MTLBuffer> _Nullable beta;
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull gradientForGamma;
@property (readonly, nonatomic) id<MTLBuffer> _Nonnull gradientForBeta;
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf textureDescriptor:(MTLTextureDescriptor * _Nonnull)descriptor __attribute__((unavailable));
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf __attribute__((unavailable));
+ (nonnull instancetype)temporaryStateWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf bufferSize:(size_t)bufferSize __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device textureDescriptor:(MTLTextureDescriptor * _Nonnull)descriptor __attribute__((unavailable));
- (nonnull instancetype)initWithResource:(id<MTLResource> _Nullable)resource __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device bufferSize:(size_t)bufferSize __attribute__((unavailable));
@end

typedef NSArray<MPSCNNGroupNormalizationGradientState *> MPSCNNGroupNormalizationGradientStateBatch API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0));

API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0))
@protocol MPSCNNGroupNormalizationDataSource <NSObject, NSCopying>
- (float * _Nullable)gamma;
- (float * _Nullable)beta;
@property (readonly, nonatomic) NSUInteger numberOfFeatureChannels;
@property (readwrite, nonatomic) NSUInteger numberOfGroups;
- (NSString * _Nullable)label;
@optional
- (MPSCNNNormalizationGammaAndBetaState * _Nullable)updateGammaAndBetaWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer groupNormalizationStateBatch:(MPSCNNGroupNormalizationGradientStateBatch * _Nonnull)groupNormalizationStateBatch;
- (BOOL)updateGammaAndBetaWithGroupNormalizationStateBatch:(MPSCNNGroupNormalizationGradientStateBatch * _Nonnull)groupNormalizationStateBatch;
- (float)epsilon;
- (void)encodeWithCoder:(NSCoder * _Nonnull)aCoder;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder;
@property (readonly, class) BOOL supportsSecureCoding;
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNGroupNormalization : MPSCNNKernel
@property (readwrite, nonatomic) float epsilon;
@property (readonly, retain, nonatomic, nonnull) id<MPSCNNGroupNormalizationDataSource> dataSource;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataSource:(nonnull id<MPSCNNGroupNormalizationDataSource>)dataSource __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)reloadGammaAndBetaFromDataSource;
- (void)reloadGammaAndBetaWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer gammaAndBetaState:(MPSCNNNormalizationGammaAndBetaState * _Nonnull)gammaAndBetaState;
- (MPSCNNGroupNormalizationGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage;
- (MPSCNNGroupNormalizationGradientState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNGroupNormalizationGradient : MPSCNNGradientKernel
@end

#ifdef __cplusplus
}
#endif
