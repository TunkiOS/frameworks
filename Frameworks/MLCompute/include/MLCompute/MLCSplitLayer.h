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
@interface MLCSplitLayer : MLCLayer
@property (readonly, nonatomic) NSUInteger dimension;
@property (readonly, nonatomic) NSUInteger splitCount;
@property (readonly, copy, nonatomic, nullable) NSArray<NSNumber *> *splitSectionLengths __attribute__((swift_private));
+ (nonnull instancetype)layerWithSplitCount:(NSUInteger)splitCount dimension:(NSUInteger)dimension;
+ (nonnull instancetype)layerWithSplitSectionLengths:(nonnull NSArray<NSNumber *> *)splitSectionLengths dimension:(NSUInteger)dimension __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
