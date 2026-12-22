#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNNeuronType.h>
#import <MPSMatrix/MPSMatrix.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixFullyConnected : MPSMatrixBinaryKernel
@property (readwrite, nonatomic) NSUInteger sourceNumberOfFeatureVectors;
@property (readwrite, nonatomic) NSUInteger sourceInputFeatureChannels;
@property (readwrite, nonatomic) NSUInteger sourceOutputFeatureChannels;
@property (readwrite, nonatomic) double alpha;
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC;
- (MPSCNNNeuronType)neuronType;
- (float)neuronParameterA;
- (float)neuronParameterB;
- (float)neuronParameterC;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix weightMatrix:(MPSMatrix * _Nonnull)weightMatrix biasVector:(MPSVector * _Nullable)biasVector resultMatrix:(MPSMatrix * _Nonnull)resultMatrix __attribute__((swift_name("encode(commandBuffer:inputMatrix:weightMatrix:biasVector:resultMatrix:)")));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSMatrixFullyConnectedGradient : MPSMatrixBinaryKernel
@property (readwrite, nonatomic) NSUInteger sourceNumberOfFeatureVectors;
@property (readwrite, nonatomic) NSUInteger sourceOutputFeatureChannels;
@property (readwrite, nonatomic) NSUInteger sourceInputFeatureChannels;
@property (readwrite, nonatomic) double alpha;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeGradientForDataToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(const MPSMatrix * _Nonnull)gradientMatrix weightMatrix:(const MPSMatrix * _Nonnull)weightMatrix resultGradientForDataMatrix:(MPSMatrix * _Nonnull)resultGradientForDataMatrix;
- (void)encodeGradientForWeightsAndBiasToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(const MPSMatrix * _Nonnull)gradientMatrix inputMatrix:(const MPSMatrix * _Nonnull)inputMatrix resultGradientForWeightMatrix:(MPSMatrix * _Nonnull)resultGradientForWeightMatrix resultGradientForBiasVector:(MPSVector * _Nullable)resultGradientForBiasVector;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device;
@end

#ifdef __cplusplus
}
#endif
