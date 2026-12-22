#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKComponent;

#ifdef __cplusplus
extern "C" {
#endif

/// A thing in a game, which is what its components make it. It has at most one component of each class.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKEntity : NSObject <NSCopying, NSSecureCoding>
/// Makes an entity with no components.
+ (nonnull instancetype)entity;
/// Makes an entity with no components.
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
/// Updates each component by a time in seconds.
- (void)updateWithDeltaTime:(NSTimeInterval)seconds;
/// The entity's components.
@property (readonly, retain, nonatomic) NSArray<GKComponent *> * _Nonnull components;
/// Adds a component. It takes the place of one of the same class.
- (void)addComponent:(nonnull GKComponent *)component;
/// Removes the component of a class.
- (void)removeComponentForClass:(nonnull Class)componentClass __attribute__((swift_private)) NS_REFINED_FOR_SWIFT;
/// The component of exactly a class, or nil if there is none.
- (nullable GKComponent *)componentForClass:(nonnull Class)componentClass __attribute__((swift_private)) NS_REFINED_FOR_SWIFT;
@end

#ifdef __cplusplus
}
#endif
