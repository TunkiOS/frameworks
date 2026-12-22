#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCLayer.h>
#import <MLCompute/MLCMatMulDescriptor.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCMatMulLayer : MLCLayer
@property (readonly, copy, nonatomic) MLCMatMulDescriptor * _Nonnull descriptor;
+ (instancetype _Nullable)layerWithDescriptor:(nonnull MLCMatMulDescriptor *)descriptor;
@end

#ifdef __cplusplus
}
#endif
