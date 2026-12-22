#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCDevice;
@class MLCTensor;
@class MLCActivationDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCActivationLayer : MLCLayer
@property (readonly, copy, nonatomic) MLCActivationDescriptor * _Nonnull descriptor;
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCActivationDescriptor *)descriptor;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull reluLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull relu6Layer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull leakyReLULayer;
+ (nonnull instancetype)leakyReLULayerWithNegativeSlope:(float)negativeSlope __attribute__((swift_name("leakyReLU(negativeSlope:)")));
+ (nonnull instancetype)linearLayerWithScale:(float)scale bias:(float)bias __attribute__((swift_name("linear(scale:bias:)")));
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull sigmoidLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull hardSigmoidLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull tanhLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull absoluteLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull softPlusLayer;
+ (nonnull instancetype)softPlusLayerWithBeta:(float)beta __attribute__((swift_name("softPlus(beta:)")));
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull softSignLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull eluLayer;
+ (nonnull instancetype)eluLayerWithA:(float)a __attribute__((swift_name("elu(a:)")));
+ (nonnull instancetype)relunLayerWithA:(float)a b:(float)b __attribute__((swift_name("relun(a:b:)")));
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull logSigmoidLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull seluLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull celuLayer;
+ (nonnull instancetype)celuLayerWithA:(float)a __attribute__((swift_name("celu(a:)")));
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull hardShrinkLayer;
+ (nonnull instancetype)hardShrinkLayerWithA:(float)a __attribute__((swift_name("hardShrink(a:)")));
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull softShrinkLayer;
+ (nonnull instancetype)softShrinkLayerWithA:(float)a __attribute__((swift_name("softShrink(a:)")));
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull tanhShrinkLayer;
+ (nonnull instancetype)thresholdLayerWithThreshold:(float)threshold replacement:(float)replacement __attribute__((swift_name("threshold(_:replacement:)")));
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull geluLayer;
@property (readonly, nonatomic, class) MLCActivationLayer * _Nonnull hardSwishLayer;
+ (nonnull instancetype)clampLayerWithMinValue:(float)minValue maxValue:(float)maxValue __attribute__((swift_name("clamp(min:max:)")));
@end

#ifdef __cplusplus
}
#endif
