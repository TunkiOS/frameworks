#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What an animation running alongside a focus move knows about it.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@protocol UIFocusAnimationContext <NSObject>
/// How long the move's animation lasts, in seconds.
@property (nonatomic, readonly) NSTimeInterval duration;
@end

/// Collects animations to run alongside a focus move. The blocks run only
/// when the move they belong to animates; a coordinator made by hand, or
/// any coordinator here where focus never moves, keeps them unrun.
API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIFocusAnimationCoordinator : NSObject
/// Adds animations to run with the move, and a block for when they end.
- (void)addCoordinatedAnimations:(nullable void (^)(void))animations completion:(nullable void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
/// Adds animations to run as an item gains focus.
- (void)addCoordinatedFocusingAnimations:(void (^ _Nullable)(id<UIFocusAnimationContext> animationContext))animations completion:(void (^ _Nullable)(void))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// Adds animations to run as an item loses focus.
- (void)addCoordinatedUnfocusingAnimations:(void (^ _Nullable)(id<UIFocusAnimationContext> animationContext))animations completion:(void (^ _Nullable)(void))completion NS_SWIFT_DISABLE_ASYNC API_AVAILABLE(ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);

/// Runs the collected animations at once, as a move of the duration, then
/// their completions: what a platform layer calls when focus moves.
- (void)_compatRunAnimationsWithDuration:(NSTimeInterval)duration;
@end

NS_ASSUME_NONNULL_END
