#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCDevice;
@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCDropoutLayer : MLCLayer
@property (readonly, nonatomic) float rate;
@property (readonly, nonatomic) NSUInteger seed;
+ (nonnull instancetype)layerWithRate:(float)rate seed:(NSUInteger)seed;
@end

#ifdef __cplusplus
}
#endif
