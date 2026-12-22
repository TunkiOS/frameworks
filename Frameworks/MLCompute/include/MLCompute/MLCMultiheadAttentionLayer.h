#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>
#import <MLCompute/MLCMultiheadAttentionDescriptor.h>

@class MLCDevice;
@class MLCTensor;
@class MLCTensorData;
@class MLCTensorParameter;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCMultiheadAttentionLayer : MLCLayer
@property (readonly, copy, nonatomic) MLCMultiheadAttentionDescriptor * _Nonnull descriptor;
@property (readonly, retain, nonatomic) NSArray<MLCTensor *> * _Nonnull weights;
@property (readonly, retain, nonatomic, nullable) NSArray<MLCTensor *> *biases;
@property (readonly, retain, nonatomic, nullable) NSArray<MLCTensor *> *attentionBiases;
@property (readonly, retain, nonatomic) NSArray<MLCTensorParameter *> * _Nonnull weightsParameters;
@property (readonly, retain, nonatomic, nullable) NSArray<MLCTensorParameter *> *biasesParameters;
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCMultiheadAttentionDescriptor *)descriptor weights:(nonnull NSArray<MLCTensor *> *)weights biases:(NSArray<MLCTensor *> * _Nullable)biases attentionBiases:(NSArray<MLCTensor *> * _Nullable)attentionBiases;
@end

#ifdef __cplusplus
}
#endif
