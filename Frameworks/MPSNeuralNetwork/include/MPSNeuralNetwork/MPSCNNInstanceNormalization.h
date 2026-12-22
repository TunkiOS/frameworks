#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>
#import <MPSNeuralNetwork/MPSCNNNormalizationWeights.h>

@class MPSCNNInstanceNormalization;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNInstanceNormalizationGradientState : MPSNNGradientState
@property (readonly, retain, nonatomic, nonnull) MPSCNNInstanceNormalization *instanceNormalization;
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

typedef NSArray<MPSCNNInstanceNormalizationGradientState *> MPSCNNInstanceNormalizationGradientStateBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));

API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3))
@protocol MPSCNNInstanceNormalizationDataSource <NSObject, NSCopying>
- (float * _Nullable)gamma;
- (float * _Nullable)beta;
@property (readonly, nonatomic) NSUInteger numberOfFeatureChannels;
- (NSString * _Nullable)label;
@optional
- (MPSCNNNormalizationGammaAndBetaState * _Nullable)updateGammaAndBetaWithCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer instanceNormalizationStateBatch:(MPSCNNInstanceNormalizationGradientStateBatch * _Nonnull)instanceNormalizationStateBatch;
- (BOOL)updateGammaAndBetaWithInstanceNormalizationStateBatch:(MPSCNNInstanceNormalizationGradientStateBatch * _Nonnull)instanceNormalizationStateBatch;
- (float)epsilon;
- (void)encodeWithCoder:(NSCoder * _Nonnull)aCoder;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder;
@property (readonly, class) BOOL supportsSecureCoding;
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (BOOL)load API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13));
- (void)purge API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNInstanceNormalization : MPSCNNKernel
@property (readwrite, nonatomic) float epsilon;
@property (readonly, retain, nonatomic, nonnull) id<MPSCNNInstanceNormalizationDataSource> dataSource;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device dataSource:(nonnull id<MPSCNNInstanceNormalizationDataSource>)dataSource __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)reloadDataSource:(id<MPSCNNInstanceNormalizationDataSource> _Nonnull)dataSource API_DEPRECATED("No longer supported.", macos(10.13.4, 10.14), ios(11.3, 12.0), tvos(11.3, 12.0)) API_UNAVAILABLE(macCatalyst);
- (void)reloadGammaAndBetaFromDataSource API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
- (void)reloadGammaAndBetaWithCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer gammaAndBetaState:(MPSCNNNormalizationGammaAndBetaState * _Nonnull)gammaAndBetaState;
- (MPSCNNInstanceNormalizationGradientState * _Nullable)resultStateForSourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage;
- (MPSCNNInstanceNormalizationGradientState * _Nullable)temporaryResultStateForCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationImage:(MPSImage * _Nonnull)destinationImage;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNInstanceNormalizationGradient : MPSCNNGradientKernel
@end

#ifdef __cplusplus
}
#endif
