#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>
#import <MLCompute/MLCActivationDescriptor.h>
#import <MLCompute/MLCLSTMDescriptor.h>

@class MLCDevice;
@class MLCTensor;
@class MLCTensorParameter;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCLSTMLayer : MLCLayer
@property (readonly, copy, nonatomic) MLCLSTMDescriptor * _Nonnull descriptor;
@property (readonly, copy, nonatomic) NSArray<MLCActivationDescriptor *> * _Nonnull gateActivations;
@property (readonly, copy, nonatomic) MLCActivationDescriptor * _Nonnull outputResultActivation;
@property (readonly, retain, nonatomic) NSArray<MLCTensor *> * _Nonnull inputWeights;
@property (readonly, retain, nonatomic) NSArray<MLCTensor *> * _Nonnull hiddenWeights;
@property (readonly, retain, nonatomic, nullable) NSArray<MLCTensor *> *peepholeWeights;
@property (readonly, retain, nonatomic, nullable) NSArray<MLCTensor *> *biases;
@property (readonly, retain, nonatomic) NSArray<MLCTensorParameter *> * _Nonnull inputWeightsParameters;
@property (readonly, retain, nonatomic) NSArray<MLCTensorParameter *> * _Nonnull hiddenWeightsParameters;
@property (readonly, retain, nonatomic, nullable) NSArray<MLCTensorParameter *> *peepholeWeightsParameters;
@property (readonly, retain, nonatomic, nullable) NSArray<MLCTensorParameter *> *biasesParameters;
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCLSTMDescriptor *)descriptor inputWeights:(nonnull NSArray<MLCTensor *> *)inputWeights hiddenWeights:(nonnull NSArray<MLCTensor *> *)hiddenWeights biases:(NSArray<MLCTensor *> * _Nullable)biases;
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCLSTMDescriptor *)descriptor inputWeights:(nonnull NSArray<MLCTensor *> *)inputWeights hiddenWeights:(nonnull NSArray<MLCTensor *> *)hiddenWeights peepholeWeights:(NSArray<MLCTensor *> * _Nullable)peepholeWeights biases:(NSArray<MLCTensor *> * _Nullable)biases;
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCLSTMDescriptor *)descriptor inputWeights:(nonnull NSArray<MLCTensor *> *)inputWeights hiddenWeights:(nonnull NSArray<MLCTensor *> *)hiddenWeights peepholeWeights:(NSArray<MLCTensor *> * _Nullable)peepholeWeights biases:(NSArray<MLCTensor *> * _Nullable)biases gateActivations:(nonnull NSArray<MLCActivationDescriptor *> *)gateActivations outputResultActivation:(nonnull MLCActivationDescriptor *)outputResultActivation;
@end

#ifdef __cplusplus
}
#endif
