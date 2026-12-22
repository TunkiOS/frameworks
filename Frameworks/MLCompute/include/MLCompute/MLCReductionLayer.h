#pragma once
#include <os/availability.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCDevice;
@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCReductionLayer : MLCLayer
@property (readonly, nonatomic) MLCReductionType reductionType;
@property (readonly, nonatomic) NSUInteger dimension;
@property (readonly, nonatomic) NSArray<NSNumber *> *dimensions __attribute__((swift_private)) API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5));
+ (instancetype _Nullable)layerWithReductionType:(MLCReductionType)reductionType dimension:(NSUInteger)dimension;
+ (instancetype _Nullable)layerWithReductionType:(MLCReductionType)reductionType dimensions:(nonnull NSArray<NSNumber *> *)dimensions API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
