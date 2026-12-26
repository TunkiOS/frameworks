#import <Foundation/Foundation.h>
#import <UIKit/UIFocus.h>
#import <UIKit/UIScene.h>

NS_ASSUME_NONNULL_BEGIN

/// Tracks which item of a window scene holds focus and moves it on request.
/// Focus never moves here: there is no focus engine, so the focused item
/// stays nil and requests are recorded only.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIFocusSystem : NSObject
/// The item holding focus, nil when none has it.
@property (nonatomic, weak, readonly, nullable) id<UIFocusItem> focusedItem API_AVAILABLE(tvos(12.0), ios(12.0)) API_UNAVAILABLE(watchos);
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
/// The focus system of the window scene the environment is in; nil when it
/// is in none.
+ (nullable UIFocusSystem *)focusSystemForEnvironment:(id<UIFocusEnvironment>)environment NS_SWIFT_NAME(__focusSystem(for:)) API_AVAILABLE(tvos(12.0), ios(12.0)) API_UNAVAILABLE(watchos);
/// Asks for focus to move to the environment, or to the item it prefers, at
/// the next update.
- (void)requestFocusUpdateToEnvironment:(id<UIFocusEnvironment>)environment API_AVAILABLE(tvos(12.0), ios(12.0)) API_UNAVAILABLE(watchos);
/// Carries out a requested update now.
- (void)updateFocusIfNeeded API_AVAILABLE(tvos(12.0), ios(12.0)) API_UNAVAILABLE(watchos);
/// Whether the other environment is the environment or inside it, following
/// parent environments up from the other.
+ (BOOL)environment:(id<UIFocusEnvironment>)environment containsEnvironment:(id<UIFocusEnvironment>)otherEnvironment NS_REFINED_FOR_SWIFT;

/// A focus system for a window scene.
- (instancetype)initWithCompatScene:(UIWindowScene *)scene NS_DESIGNATED_INITIALIZER;
/// The environment of the last request not yet carried out.
@property (nonatomic, readonly, nullable) id<UIFocusEnvironment> _compatPendingRequest;
@end

/// The focus system of a window scene.
@interface UIWindowScene (UIFocusSystem)
/// The scene's focus system, made the first time it is asked for.
@property (nonatomic, readonly, nullable) UIFocusSystem *focusSystem API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
@end

NS_ASSUME_NONNULL_END
