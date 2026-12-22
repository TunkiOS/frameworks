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
@interface MLCReshapeLayer : MLCLayer
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *shape __attribute__((swift_private)) API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5));
+ (instancetype _Nullable)layerWithShape:(nonnull NSArray<NSNumber *> *)shape __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
