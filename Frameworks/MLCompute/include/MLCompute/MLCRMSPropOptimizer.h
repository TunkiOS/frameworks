#pragma once
#include <os/availability.h>
#import <MLCompute/MLCompute.h>

@class MLCDevice;
@class MLCOptimizerDescriptor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 100000))
@interface MLCRMSPropOptimizer : MLCOptimizer <NSCopying>
@property (readonly, nonatomic) float momentumScale;
@property (readonly, nonatomic) float alpha;
@property (readonly, nonatomic) float epsilon;
@property (readonly, nonatomic) BOOL isCentered;
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor;
+ (nonnull instancetype)optimizerWithDescriptor:(nonnull MLCOptimizerDescriptor *)optimizerDescriptor momentumScale:(float)momentumScale alpha:(float)alpha epsilon:(float)epsilon isCentered:(BOOL)isCentered;
@end

#ifdef __cplusplus
}
#endif
