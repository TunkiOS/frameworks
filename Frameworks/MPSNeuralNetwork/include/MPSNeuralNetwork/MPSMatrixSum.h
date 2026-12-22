#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNNeuronType.h>
#import <MPSMatrix/MPSMatrix.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixSum : MPSKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device count:(NSUInteger)count rows:(NSUInteger)rows columns:(NSUInteger)columns transpose:(BOOL)transpose __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) NSUInteger rows;
@property (readonly, nonatomic) NSUInteger columns;
@property (readonly, nonatomic) NSUInteger count;
@property (readonly, nonatomic) BOOL transpose;
@property (readwrite, nonatomic) MTLOrigin resultMatrixOrigin;
- (void)setNeuronType:(MPSCNNNeuronType)neuronType parameterA:(float)parameterA parameterB:(float)parameterB parameterC:(float)parameterC;
- (MPSCNNNeuronType)neuronType;
@property (readonly, nonatomic) float neuronParameterA;
@property (readonly, nonatomic) float neuronParameterB;
@property (readonly, nonatomic) float neuronParameterC;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)buffer sourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices resultMatrix:(MPSMatrix * _Nonnull)resultMatrix scaleVector:(MPSVector * _Nullable)scaleVector offsetVector:(MPSVector * _Nullable)offsetVector biasVector:(MPSVector * _Nullable)biasVector startIndex:(NSUInteger)startIndex;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
