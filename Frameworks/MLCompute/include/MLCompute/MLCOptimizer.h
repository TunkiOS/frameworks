#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

@class MLCDevice;
@class MLCDeviceOptimizer;
@class MLCOptimizerDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCOptimizer : NSObject <NSCopying>
@property (readwrite, nonatomic) float learningRate;
@property (readonly, nonatomic) float gradientRescale;
@property (readwrite, nonatomic) BOOL appliesGradientClipping;
@property (readonly, nonatomic) float gradientClipMax;
@property (readonly, nonatomic) float gradientClipMin;
@property (readonly, nonatomic) float regularizationScale;
@property (readonly, nonatomic) MLCRegularizationType regularizationType;
@property (readonly, nonatomic) MLCGradientClippingType gradientClippingType API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, nonatomic) float maximumClippingNorm API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, nonatomic) float customGlobalNorm API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
