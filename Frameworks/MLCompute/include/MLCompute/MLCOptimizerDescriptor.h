#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCOptimizerDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) float learningRate;
@property (readonly, nonatomic) float gradientRescale;
@property (readonly, nonatomic) BOOL appliesGradientClipping;
@property (readonly, nonatomic) float gradientClipMax;
@property (readonly, nonatomic) float gradientClipMin;
@property (readonly, nonatomic) float regularizationScale;
@property (readonly, nonatomic) MLCRegularizationType regularizationType;
@property (readonly, nonatomic) MLCGradientClippingType gradientClippingType API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, nonatomic) float maximumClippingNorm API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, nonatomic) float customGlobalNorm API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
+ (nonnull instancetype)descriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale regularizationType:(MLCRegularizationType)regularizationType regularizationScale:(float)regularizationScale;
+ (nonnull instancetype)descriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale appliesGradientClipping:(BOOL)appliesGradientClipping gradientClipMax:(float)gradientClipMax gradientClipMin:(float)gradientClipMin regularizationType:(MLCRegularizationType)regularizationType regularizationScale:(float)regularizationScale;
+ (nonnull instancetype)descriptorWithLearningRate:(float)learningRate gradientRescale:(float)gradientRescale appliesGradientClipping:(BOOL)appliesGradientClipping gradientClippingType:(MLCGradientClippingType)gradientClippingType gradientClipMax:(float)gradientClipMax gradientClipMin:(float)gradientClipMin maximumClippingNorm:(float)maximumClippingNorm customGlobalNorm:(float)customGlobalNorm regularizationType:(MLCRegularizationType)regularizationType regularizationScale:(float)regularizationScale API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

#ifdef __cplusplus
}
#endif
