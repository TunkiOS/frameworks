#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCDevice;
@class MLCConvolutionDescriptor;
@class MLCTensor;
@class MLCTensorParameter;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCFullyConnectedLayer : MLCLayer
@property (readonly, copy, nonatomic) MLCConvolutionDescriptor * _Nonnull descriptor;
@property (readonly, retain, nonatomic) MLCTensor * _Nonnull weights;
@property (readonly, retain, nonatomic, nullable) MLCTensor *biases;
@property (readonly, retain, nonatomic) MLCTensorParameter * _Nonnull weightsParameter;
@property (readonly, retain, nonatomic, nullable) MLCTensorParameter *biasesParameter;
+ (instancetype _Nullable)layerWithWeights:(nonnull MLCTensor *)weights biases:(MLCTensor * _Nullable)biases descriptor:(nonnull MLCConvolutionDescriptor *)descriptor;
@end

#ifdef __cplusplus
}
#endif
