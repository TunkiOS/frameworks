#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCMatMulDescriptor : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) float alpha;
@property (readonly, nonatomic) BOOL transposesX;
@property (readonly, nonatomic) BOOL transposesY;
+ (instancetype _Nullable)descriptorWithAlpha:(float)alpha transposesX:(BOOL)transposesX transposesY:(BOOL)transposesY;
+ (nonnull instancetype)descriptor __attribute__((swift_name("init()")));
@end

#ifdef __cplusplus
}
#endif
