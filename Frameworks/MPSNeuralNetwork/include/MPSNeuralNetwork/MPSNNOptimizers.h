#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSMatrix/MPSMatrixTypes.h>
#import <MPSNeuralNetwork/MPSCNNConvolution.h>
#import <MPSNeuralNetwork/MPSCNNBatchNormalization.h>
#import <MPSNeuralNetwork/MPSCNNInstanceNormalization.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSNNRegularizationType : NSUInteger;
typedef enum MPSNNRegularizationType MPSNNRegularizationType;

enum API_AVAILABLE(macos(10.14)) MPSNNRegularizationType : NSUInteger {
    MPSNNRegularizationTypeNone API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)) __attribute__((swift_name("None"))) = 0,
    MPSNNRegularizationTypeL1 API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)) = 1,
    MPSNNRegularizationTypeL2 API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0)) = 2
};

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSNNOptimizerDescriptor : NSObject
@property (readwrite, nonatomic) float learningRate;
@property (readwrite, nonatomic) float gradientRescale;
@property (readwrite, nonatomic) BOOL applyGradientClipping;
@property (readwrite, nonatomic) float gradientClipMax;
@property (readwrite, nonatomic) float gradientClipMin;
@property (readwrite, nonatomic) float regularizationScale;
@property (readwrite, nonatomic) MPSNNRegularizationType regularizationType;
- (nonnull instancetype)initWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale regularizationType:(MPSNNRegularizationType)regularizationType regularizationScale:(float)regularizationScale;
- (nonnull instancetype)initWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale applyGradientClipping:(BOOL)applyGradientClipping gradientClipMax:(float)gradientClipMax gradientClipMin:(float)gradientClipMin regularizationType:(MPSNNRegularizationType)regularizationType regularizationScale:(float)regularizationScale;
+ (nonnull instancetype)optimizerDescriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale regularizationType:(MPSNNRegularizationType)regularizationType regularizationScale:(float)regularizationScale;
+ (nonnull instancetype)optimizerDescriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale applyGradientClipping:(BOOL)applyGradientClipping gradientClipMax:(float)gradientClipMax gradientClipMin:(float)gradientClipMin regularizationType:(MPSNNRegularizationType)regularizationType regularizationScale:(float)regularizationScale;
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSNNOptimizer : MPSKernel
@property (readonly, nonatomic) float learningRate;
@property (readonly, nonatomic) float gradientRescale;
@property (readwrite, nonatomic) BOOL applyGradientClipping;
@property (readonly, nonatomic) float gradientClipMax;
@property (readonly, nonatomic) float gradientClipMin;
@property (readonly, nonatomic) float regularizationScale;
@property (readonly, nonatomic) MPSNNRegularizationType regularizationType;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)setLearningRate:(float)newLearningRate;
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSNNOptimizerStochasticGradientDescent : MPSNNOptimizer
@property (readonly, nonatomic) float momentumScale;
@property (readonly, nonatomic) BOOL useNesterovMomentum API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) BOOL useNestrovMomentum;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device learningRate:(float)learningRate;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device momentumScale:(float)momentumScale useNesterovMomentum:(BOOL)useNesterovMomentum optimizerDescriptor:(nonnull MPSNNOptimizerDescriptor *)optimizerDescriptor API_AVAILABLE(macos(11.0), ios(14.0), macCatalyst(14.0), tvos(14.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device momentumScale:(float)momentumScale useNestrovMomentum:(BOOL)useNestrovMomentum optimizerDescriptor:(nonnull MPSNNOptimizerDescriptor *)optimizerDescriptor;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientVector:(nonnull MPSVector *)inputGradientVector inputValuesVector:(nonnull MPSVector *)inputValuesVector inputMomentumVector:(nullable MPSVector *)inputMomentumVector resultValuesVector:(nonnull MPSVector *)resultValuesVector __attribute__((swift_name("encode(commandBuffer:inputGradientVector:inputValuesVector:inputMomentumVector:resultValuesVector:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientMatrix:(nonnull MPSMatrix *)inputGradientMatrix inputValuesMatrix:(nonnull MPSMatrix *)inputValuesMatrix inputMomentumMatrix:(nullable MPSMatrix *)inputMomentumMatrix resultValuesMatrix:(nonnull MPSMatrix *)resultValuesMatrix API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:inputGradientMatrix:inputValuesMatrix:inputMomentumMatrix:resultValuesMatrix:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer convolutionGradientState:(MPSCNNConvolutionGradientState * _Nonnull)convolutionGradientState convolutionSourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)convolutionSourceState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors resultState:(nonnull MPSCNNConvolutionWeightsAndBiasesState *)resultState __attribute__((swift_name("encode(commandBuffer:convolutionGradientState:convolutionSourceState:inputMomentumVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState __attribute__((swift_name("encode(commandBuffer:batchNormalizationState:inputMomentumVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationGradientState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationGradientState batchNormalizationSourceState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationSourceState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState __attribute__((swift_name("encode(commandBuffer:batchNormalizationGradientState:batchNormalizationSourceState:inputMomentumVectors:resultState:)")));
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSNNOptimizerRMSProp : MPSNNOptimizer
@property (readonly, nonatomic) double decay;
@property (readonly, nonatomic) float epsilon;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device learningRate:(float)learningRate;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device decay:(double)decay epsilon:(float)epsilon optimizerDescriptor:(nonnull MPSNNOptimizerDescriptor *)optimizerDescriptor;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientVector:(nonnull MPSVector *)inputGradientVector inputValuesVector:(nonnull MPSVector *)inputValuesVector inputSumOfSquaresVector:(nonnull MPSVector *)inputSumOfSquaresVector resultValuesVector:(nonnull MPSVector *)resultValuesVector __attribute__((swift_name("encode(commandBuffer:inputGradientVector:inputValuesVector:inputSumOfSquaresVector:resultValuesVector:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientMatrix:(nonnull MPSMatrix *)inputGradientMatrix inputValuesMatrix:(nonnull MPSMatrix *)inputValuesMatrix inputSumOfSquaresMatrix:(nonnull MPSMatrix *)inputSumOfSquaresMatrix resultValuesMatrix:(nonnull MPSMatrix *)resultValuesMatrix API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:inputGradientMatrix:inputValuesMatrix:inputSumOfSquaresMatrix:resultValuesMatrix:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer convolutionGradientState:(MPSCNNConvolutionGradientState * _Nonnull)convolutionGradientState convolutionSourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)convolutionSourceState inputSumOfSquaresVectors:(nullable NSArray<MPSVector *> *)inputSumOfSquaresVectors resultState:(nonnull MPSCNNConvolutionWeightsAndBiasesState *)resultState __attribute__((swift_name("encode(commandBuffer:convolutionGradientState:convolutionSourceState:inputSumOfSquaresVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState inputSumOfSquaresVectors:(nullable NSArray<MPSVector *> *)inputSumOfSquaresVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState __attribute__((swift_name("encode(commandBuffer:batchNormalizationState:inputSumOfSquaresVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationGradientState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationGradientState batchNormalizationSourceState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationSourceState inputSumOfSquaresVectors:(nullable NSArray<MPSVector *> *)inputSumOfSquaresVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState __attribute__((swift_name("encode(commandBuffer:batchNormalizationGradientState:batchNormalizationSourceState:inputSumOfSquaresVectors:resultState:)")));
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSNNOptimizerAdam : MPSNNOptimizer
@property (readonly, nonatomic) double beta1;
@property (readonly, nonatomic) double beta2;
@property (readonly, nonatomic) float epsilon;
@property (readwrite, nonatomic) NSUInteger timeStep;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device learningRate:(float)learningRate;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device beta1:(double)beta1 beta2:(double)beta2 epsilon:(float)epsilon timeStep:(NSUInteger)timeStep optimizerDescriptor:(nonnull MPSNNOptimizerDescriptor *)optimizerDescriptor;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientVector:(nonnull MPSVector *)inputGradientVector inputValuesVector:(nonnull MPSVector *)inputValuesVector inputMomentumVector:(nonnull MPSVector *)inputMomentumVector inputVelocityVector:(nonnull MPSVector *)inputVelocityVector resultValuesVector:(nonnull MPSVector *)resultValuesVector __attribute__((swift_name("encode(commandBuffer:inputGradientVector:inputValuesVector:inputMomentumVector:inputVelocityVector:resultValuesVector:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientMatrix:(nonnull MPSMatrix *)inputGradientMatrix inputValuesMatrix:(nonnull MPSMatrix *)inputValuesMatrix inputMomentumMatrix:(nonnull MPSMatrix *)inputMomentumMatrix inputVelocityMatrix:(nonnull MPSMatrix *)inputVelocityMatrix resultValuesMatrix:(nonnull MPSMatrix *)resultValuesMatrix API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:inputGradientMatrix:inputValuesMatrix:inputMomentumMatrix:inputVelocityMatrix:resultValuesMatrix:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientVector:(nonnull MPSVector *)inputGradientVector inputValuesVector:(nonnull MPSVector *)inputValuesVector inputMomentumVector:(nonnull MPSVector *)inputMomentumVector inputVelocityVector:(nonnull MPSVector *)inputVelocityVector maximumVelocityVector:(nullable MPSVector *)maximumVelocityVector resultValuesVector:(nonnull MPSVector *)resultValuesVector API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:inputGradientVector:inputValuesVector:inputMomentumVector:inputVelocityVector:maximumVelocityVector:resultValuesVector:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputGradientMatrix:(nonnull MPSMatrix *)inputGradientMatrix inputValuesMatrix:(nonnull MPSMatrix *)inputValuesMatrix inputMomentumMatrix:(nonnull MPSMatrix *)inputMomentumMatrix inputVelocityMatrix:(nonnull MPSMatrix *)inputVelocityMatrix maximumVelocityMatrix:(nullable MPSMatrix *)maximumVelocityMatrix resultValuesMatrix:(nonnull MPSMatrix *)resultValuesMatrix API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:inputGradientMatrix:inputValuesMatrix:inputMomentumMatrix:inputVelocityMatrix:maximumVelocityMatrix:resultValuesMatrix:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer convolutionGradientState:(MPSCNNConvolutionGradientState * _Nonnull)convolutionGradientState convolutionSourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)convolutionSourceState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nullable NSArray<MPSVector *> *)inputVelocityVectors resultState:(nonnull MPSCNNConvolutionWeightsAndBiasesState *)resultState __attribute__((swift_name("encode(commandBuffer:convolutionGradientState:convolutionSourceState:inputMomentumVectors:inputVelocityVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer convolutionGradientState:(MPSCNNConvolutionGradientState * _Nonnull)convolutionGradientState convolutionSourceState:(MPSCNNConvolutionWeightsAndBiasesState * _Nonnull)convolutionSourceState inputMomentumVectors:(nonnull NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nonnull NSArray<MPSVector *> *)inputVelocityVectors maximumVelocityVectors:(nullable NSArray<MPSVector *> *)maximumVelocityVectors resultState:(nonnull MPSCNNConvolutionWeightsAndBiasesState *)resultState API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:convolutionGradientState:convolutionSourceState:inputMomentumVectors:inputVelocityVectors:maximumVelocityVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nullable NSArray<MPSVector *> *)inputVelocityVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState __attribute__((swift_name("encode(commandBuffer:batchNormalizationState:inputMomentumVectors:inputVelocityVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationState inputMomentumVectors:(nonnull NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nonnull NSArray<MPSVector *> *)inputVelocityVectors maximumVelocityVectors:(nullable NSArray<MPSVector *> *)maximumVelocityVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:batchNormalizationState:inputMomentumVectors:inputVelocityVectors:maximumVelocityVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationGradientState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationGradientState batchNormalizationSourceState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationSourceState inputMomentumVectors:(nullable NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nullable NSArray<MPSVector *> *)inputVelocityVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState __attribute__((swift_name("encode(commandBuffer:batchNormalizationGradientState:batchNormalizationSourceState:inputMomentumVectors:inputVelocityVectors:resultState:)")));
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer batchNormalizationGradientState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationGradientState batchNormalizationSourceState:(MPSCNNBatchNormalizationState * _Nonnull)batchNormalizationSourceState inputMomentumVectors:(nonnull NSArray<MPSVector *> *)inputMomentumVectors inputVelocityVectors:(nonnull NSArray<MPSVector *> *)inputVelocityVectors maximumVelocityVectors:(nullable NSArray<MPSVector *> *)maximumVelocityVectors resultState:(nonnull MPSCNNNormalizationGammaAndBetaState *)resultState API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((swift_name("encode(commandBuffer:batchNormalizationGradientState:batchNormalizationSourceState:inputMomentumVectors:inputVelocityVectors:maximumVelocityVectors:resultState:)")));
@end

#ifdef __cplusplus
}
#endif
