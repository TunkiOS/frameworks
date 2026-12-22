#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNNeuronType.h>
#import <MPSMatrix/MPSMatrix.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSMatrixBatchNormalization : MPSMatrixUnaryKernel
@property (readwrite, nonatomic) NSUInteger sourceNumberOfFeatureVectors;
@property (readwrite, nonatomic) NSUInteger sourceInputFeatureChannels;
@property (readwrite, nonatomic) float epsilon;
@property (readwrite, nonatomic) BOOL computeStatistics;
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC;
- (MPSCNNNeuronType)neuronType;
- (float)neuronParameterA;
- (float)neuronParameterB;
- (float)neuronParameterC;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix meanVector:(MPSVector * _Nonnull)meanVector varianceVector:(MPSVector * _Nonnull)varianceVector gammaVector:(MPSVector * _Nullable)gammaVector betaVector:(MPSVector * _Nullable)betaVector resultMatrix:(MPSMatrix * _Nonnull)resultMatrix __attribute__((swift_name("encode(commandBuffer:inputMatrix:meanVector:varianceVector:gammaVector:betaVector:resultMatrix:)")));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSMatrixBatchNormalizationGradient : MPSMatrixBinaryKernel
@property (readwrite, nonatomic) NSUInteger sourceNumberOfFeatureVectors;
@property (readwrite, nonatomic) NSUInteger sourceInputFeatureChannels;
@property (readwrite, nonatomic) float epsilon;
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC;
- (MPSCNNNeuronType)neuronType;
- (float)neuronParameterA;
- (float)neuronParameterB;
- (float)neuronParameterC;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(MPSMatrix * _Nonnull)gradientMatrix inputMatrix:(MPSMatrix * _Nonnull)inputMatrix meanVector:(MPSVector * _Nonnull)meanVector varianceVector:(MPSVector * _Nonnull)varianceVector gammaVector:(MPSVector * _Nullable)gammaVector betaVector:(MPSVector * _Nullable)betaVector resultGradientForDataMatrix:(MPSMatrix * _Nonnull)resultGradientForDataMatrix resultGradientForGammaVector:(MPSVector * _Nullable)resultGradientForGammaVector resultGradientForBetaVector:(MPSVector * _Nullable)resultGradientForBetaVector;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

#ifdef __cplusplus
}
#endif
