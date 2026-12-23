#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIInteraction.h>

NS_ASSUME_NONNULL_BEGIN

@class UIMenu, UIMenuElement, UIView;
@protocol UIEditMenuInteractionDelegate;

/// Which way an edit menu's arrow points at its target.
typedef NS_ENUM(NSInteger, UIEditMenuArrowDirection) {
    /// Up or down, wherever the menu fits.
    UIEditMenuArrowDirectionAutomatic = 0,
    /// The menu sits below the target.
    UIEditMenuArrowDirectionUp = 1,
    /// The menu sits above the target.
    UIEditMenuArrowDirectionDown = 2,
    /// The menu sits right of the target.
    UIEditMenuArrowDirectionLeft = 3,
    /// The menu sits left of the target.
    UIEditMenuArrowDirectionRight = 4,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos);

/// Where and why an edit menu is shown.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIEditMenuConfiguration : NSObject
/// Names the menu; a new UUID string when none was given.
@property (nonatomic, copy, readonly) id<NSCopying> identifier NS_REFINED_FOR_SWIFT;
/// The point the menu was asked for at, in the interaction's view.
@property (nonatomic, assign, readonly) CGPoint sourcePoint;
/// Which way the arrow should point; automatic at first.
@property (nonatomic, assign) UIEditMenuArrowDirection preferredArrowDirection;
/// Makes a configuration from its values; the class factory calls it.
- (instancetype)initWithCompatIdentifier:(nullable id<NSCopying>)identifier sourcePoint:(CGPoint)sourcePoint NS_DESIGNATED_INITIALIZER NS_SWIFT_NAME(init(_compatIdentifier:sourcePoint:));
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/// The class factory, which Swift reaches as an initializer.
@interface UIEditMenuConfiguration (UIEditMenuConfigurationFactories)
/// A configuration for a point of the interaction's view.
+ (instancetype)configurationWithIdentifier:(nullable id<NSCopying>)identifier sourcePoint:(CGPoint)sourcePoint NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(16.0), macCatalyst(16.0));
@end

/// Shows the menu of editing commands (cut, copy, paste and the like) for a view, from what its responder chain
/// can do and what its delegate adds. A platform layer draws the menu from `_compatVisibleMenu`.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIEditMenuInteraction : NSObject <UIInteraction>
/// The object that shapes the menu; not retained.
@property (nonatomic, weak, nullable, readonly) id<UIEditMenuInteractionDelegate> delegate;
/// The view the interaction was added to; not retained. Declared again here, without the protocol's weak, so that
/// Swift can give it as a computed property.
@property (nonatomic, nullable, readonly) __kindof UIView *view;
/// Makes an interaction for the delegate.
- (instancetype)initWithDelegate:(nullable id<UIEditMenuInteractionDelegate>)delegate NS_DESIGNATED_INITIALIZER;
/// Shows the menu for a configuration. Nothing happens while the view is not in a window.
- (void)presentEditMenuWithConfiguration:(UIEditMenuConfiguration *)configuration;
/// Puts the menu away, telling the delegate.
- (void)dismissMenu;
/// Asks the delegate for the menu again.
- (void)reloadVisibleMenu;
/// Asks the delegate for the target rectangle again.
- (void)updateVisibleMenuPositionAnimated:(BOOL)animated;
/// Where the menu shown was asked for, in a view's coordinates (the window's for nil); the largest numbers when
/// no menu is shown.
- (CGPoint)locationInView:(nullable UIView *)view;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The menu being shown, for a platform layer to draw; nil when none is.
@property (nonatomic, readonly, nullable) UIMenu *_compatVisibleMenu;
/// The rectangle the shown menu points at, in the interaction's view; CGRectNull when none is shown.
@property (nonatomic, readonly) CGRect _compatTargetRect;
@end

/// Lets code run alongside an edit menu's appearing or going away.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@protocol UIEditMenuInteractionAnimating <NSObject>
/// Adds animations to run with the transition.
- (void)addAnimations:(void (^)(void))animations;
/// Adds a block to run when the transition ends.
- (void)addCompletion:(void (^)(void))completion NS_SWIFT_DISABLE_ASYNC;
@end

/// Shapes an edit menu interaction's menu.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos)
@protocol UIEditMenuInteractionDelegate <NSObject>
@optional
/// The menu to show; nil shows the suggested actions, which the responder chain offers.
- (nullable UIMenu *)editMenuInteraction:(UIEditMenuInteraction *)interaction menuForConfiguration:(UIEditMenuConfiguration *)configuration suggestedActions:(NSArray<UIMenuElement *> *)suggestedActions;
/// The rectangle of the view the menu points at; CGRectNull, or no answer, for an empty one at the source point.
- (CGRect)editMenuInteraction:(UIEditMenuInteraction *)interaction targetRectForConfiguration:(UIEditMenuConfiguration *)configuration;
/// Called as the menu is about to show.
- (void)editMenuInteraction:(UIEditMenuInteraction *)interaction willPresentMenuForConfiguration:(UIEditMenuConfiguration *)configuration animator:(id<UIEditMenuInteractionAnimating>)animator;
/// Called as the menu is about to go away.
- (void)editMenuInteraction:(UIEditMenuInteraction *)interaction willDismissMenuForConfiguration:(UIEditMenuConfiguration *)configuration animator:(id<UIEditMenuInteractionAnimating>)animator;
@end

NS_ASSUME_NONNULL_END
