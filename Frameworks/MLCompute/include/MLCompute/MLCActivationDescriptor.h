#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCActivationDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) MLCActivationType activationType;
@property (readonly, nonatomic) float a;
@property (readonly, nonatomic) float b;
@property (readonly, nonatomic) float c;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (instancetype _Nullable)descriptorWithType:(MLCActivationType)activationType;
+ (instancetype _Nullable)descriptorWithType:(MLCActivationType)activationType a:(float)a;
+ (instancetype _Nullable)descriptorWithType:(MLCActivationType)activationType a:(float)a b:(float)b;
+ (instancetype _Nullable)descriptorWithType:(MLCActivationType)activationType a:(float)a b:(float)b c:(float)c;
@end

#ifdef __cplusplus
}
#endif
