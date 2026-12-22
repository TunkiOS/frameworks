#pragma once
#include <os/availability.h>
#import <MLCompute/MLCompute.h>

@class MLCDevice;
@class MLCOptimizerDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(12.0, 14.3), ios(15.0, 17.4), tvos(15.0, 17.4))
@interface MLCAdamWOptimizer : MLCOptimizer <NSCopying>
@property (readonly, nonatomic) float beta1;
@property (readonly, nonatomic) float beta2;
@property (readonly, nonatomic) float epsilon;
@property (readonly, nonatomic) BOOL usesAMSGrad;
@property (readonly, nonatomic) NSUInteger timeStep;
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor;
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor beta1:(float)beta1 beta2:(float)beta2 epsilon:(float)epsilon usesAMSGrad:(BOOL)usesAMSGrad timeStep:(NSUInteger)timeStep;
@end

#ifdef __cplusplus
}
#endif
