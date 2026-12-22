#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>

@class MLCDevice;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCPaddingLayer : MLCLayer <NSCopying>
@property (readonly, nonatomic) MLCPaddingType paddingType;
@property (readonly, nonatomic) NSUInteger paddingLeft;
@property (readonly, nonatomic) NSUInteger paddingRight;
@property (readonly, nonatomic) NSUInteger paddingTop;
@property (readonly, nonatomic) NSUInteger paddingBottom;
@property (readonly, nonatomic) float constantValue;
+ (nonnull instancetype)layerWithReflectionPadding:(nonnull NSArray<NSNumber *> *)padding __attribute__((swift_private));
+ (nonnull instancetype)layerWithSymmetricPadding:(nonnull NSArray<NSNumber *> *)padding __attribute__((swift_private));
+ (nonnull instancetype)layerWithZeroPadding:(nonnull NSArray<NSNumber *> *)padding __attribute__((swift_private));
+ (nonnull instancetype)layerWithConstantPadding:(nonnull NSArray<NSNumber *> *)padding constantValue:(float)constantValue __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
