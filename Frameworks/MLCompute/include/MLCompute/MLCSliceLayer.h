#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCLayer.h>
#import <MLCompute/MLCMatMulDescriptor.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCSliceLayer : MLCLayer
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *start __attribute__((swift_private));
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *end __attribute__((swift_private));
@property (readonly, copy, nonatomic, nullable) NSArray<NSNumber *> *stride __attribute__((swift_private));
+ (instancetype _Nullable)sliceLayerWithStart:(nonnull NSArray<NSNumber *> *)start end:(nonnull NSArray<NSNumber *> *)end stride:(NSArray<NSNumber *> * _Nullable)stride __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
