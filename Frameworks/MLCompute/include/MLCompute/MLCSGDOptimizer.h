#pragma once
#include <os/availability.h>
#import <MLCompute/MLCompute.h>

@class MLCDevice;
@class MLCOptimizerDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCSGDOptimizer : MLCOptimizer <NSCopying>
@property (readonly, nonatomic) float momentumScale;
@property (readonly, nonatomic) BOOL usesNesterovMomentum;
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor;
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor momentumScale:(float)momentumScale usesNesterovMomentum:(BOOL)usesNesterovMomentum;
@end

#ifdef __cplusplus
}
#endif
