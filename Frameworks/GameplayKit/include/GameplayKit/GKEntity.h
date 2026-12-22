#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKComponent;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKEntity : NSObject <NSCopying, NSSecureCoding>
+ (nonnull instancetype)entity;
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
@property (readonly, retain, nonatomic) NSArray<GKComponent *> * _Nonnull components;
- (void)addComponent:(nonnull GKComponent *)component;
- (void)removeComponentForClass:(nonnull Class)componentClass __attribute__((swift_private));
- (nullable GKComponent *)componentForClass:(nonnull Class)componentClass __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
