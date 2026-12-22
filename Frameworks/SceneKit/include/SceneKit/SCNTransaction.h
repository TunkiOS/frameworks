#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class CAMediaTimingFunction;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface SCNTransaction : NSObject
+ (void)begin;
+ (void)commit;
+ (void)flush;
+ (void)lock;
+ (void)unlock;
@property (nonatomic, class) CFTimeInterval animationDuration;
@property (copy, nonatomic, class, nullable) CAMediaTimingFunction *animationTimingFunction API_UNAVAILABLE(watchos);
@property (nonatomic, class) BOOL disableActions;
@property (copy, nonatomic, class, nullable) void (^completionBlock)(void);
+ (nullable id)valueForKey:(nonnull NSString *)key;
+ (void)setValue:(nullable id)value forKey:(nonnull NSString *)key;
@end

#ifdef __cplusplus
}
#endif
