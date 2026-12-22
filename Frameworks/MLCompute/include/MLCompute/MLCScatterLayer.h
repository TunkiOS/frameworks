#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.3, 14.3), ios(14.5, 17.4), tvos(14.5, 17.4))
@interface MLCScatterLayer : MLCLayer
@property (readonly, nonatomic) NSUInteger dimension;
@property (readonly, nonatomic) MLCReductionType reductionType;
+ (instancetype _Nullable)layerWithDimension:(NSUInteger)dimension reductionType:(MLCReductionType)reductionType;
@end

#ifdef __cplusplus
}
#endif
