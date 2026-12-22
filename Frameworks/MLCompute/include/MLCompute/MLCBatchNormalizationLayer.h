#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCDevice;
@class MLCTensor;
@class MLCTensorParameter;
@class MLCActivationLayer;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCBatchNormalizationLayer : MLCLayer
@property (readonly, nonatomic) NSUInteger featureChannelCount;
@property (readonly, retain, nonatomic) MLCTensor * _Nonnull mean;
@property (readonly, retain, nonatomic) MLCTensor * _Nonnull variance;
@property (readonly, retain, nonatomic, nullable) MLCTensor *beta;
@property (readonly, retain, nonatomic, nullable) MLCTensor *gamma;
@property (readonly, retain, nonatomic, nullable) MLCTensorParameter *betaParameter;
@property (readonly, retain, nonatomic, nullable) MLCTensorParameter *gammaParameter;
@property (readonly, nonatomic) float varianceEpsilon;
@property (readonly, nonatomic) float momentum;
+ (instancetype _Nullable)layerWithFeatureChannelCount:(NSUInteger)featureChannelCount mean:(nonnull MLCTensor *)mean variance:(nonnull MLCTensor *)variance beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon;
+ (instancetype _Nullable)layerWithFeatureChannelCount:(NSUInteger)featureChannelCount mean:(nonnull MLCTensor *)mean variance:(nonnull MLCTensor *)variance beta:(MLCTensor * _Nullable)beta gamma:(MLCTensor * _Nullable)gamma varianceEpsilon:(float)varianceEpsilon momentum:(float)momentum;
@end

#ifdef __cplusplus
}
#endif
