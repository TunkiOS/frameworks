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

API_DEPRECATED("No longer supported.", macos(11.3, 14.3), ios(14.5, 17.4), tvos(14.5, 17.4))
@interface MLCComparisonLayer : MLCLayer
@property (readonly, nonatomic) MLCComparisonOperation operation;
+ (nonnull instancetype)layerWithOperation:(MLCComparisonOperation)operation;
@end

#ifdef __cplusplus
}
#endif
