#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIView, UIMenuItem;

/// Which way the old edit menu's arrow points.
typedef NS_ENUM(NSInteger, UIMenuControllerArrowDirection) {
    /// Up or down, wherever the menu fits.
    UIMenuControllerArrowDefault,
    /// The menu sits below the target.
    UIMenuControllerArrowUp API_AVAILABLE(ios(3.2)),
    /// The menu sits above the target.
    UIMenuControllerArrowDown API_AVAILABLE(ios(3.2)),
    /// The menu sits right of the target.
    UIMenuControllerArrowLeft API_AVAILABLE(ios(3.2)),
    /// The menu sits left of the target.
    UIMenuControllerArrowRight API_AVAILABLE(ios(3.2)),
} API_DEPRECATED("UIMenuController is deprecated. Use UIEditMenuInteraction instead.", ios(3.2, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIMenuController.ArrowDirection);

/// The application's one edit menu, from before UIEditMenuInteraction, which it is now built on.
API_DEPRECATED("UIMenuController is deprecated. Use UIEditMenuInteraction instead.", ios(3.0, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIMenuController : NSObject
/// The shared controller.
@property (class, nonatomic, readonly) UIMenuController *sharedMenuController NS_SWIFT_NAME(shared);
/// Whether the menu shows. Setting it shows the menu at the target rectangle, when one was set.
@property (nonatomic, getter=isMenuVisible) BOOL menuVisible;
/// Shows or hides the menu at the target rectangle.
- (void)setMenuVisible:(BOOL)menuVisible API_DEPRECATED("Use showMenuFromView:rect: or hideMenuFromView: instead.", ios(3.0, 13.0)) API_UNAVAILABLE(visionos);
/// Shows or hides the menu at the target rectangle; there is no animation.
- (void)setMenuVisible:(BOOL)menuVisible animated:(BOOL)animated API_DEPRECATED("Use showMenuFromView:rect: or hideMenuFromView: instead.", ios(3.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Sets where the menu will point.
- (void)setTargetRect:(CGRect)targetRect inView:(UIView *)targetView API_DEPRECATED("Use showMenuFromView:rect: instead.", ios(3.0, 13.0)) API_UNAVAILABLE(visionos, watchos);
/// Shows the menu pointing at a rectangle of a view. Nothing happens while the view is not in a window.
- (void)showMenuFromView:(UIView *)targetView rect:(CGRect)targetRect API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Hides the menu shown for a view.
- (void)hideMenuFromView:(UIView *)targetView API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Hides the menu.
- (void)hideMenu API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// Which way the arrow points; the default at first.
@property (nonatomic) UIMenuControllerArrowDirection arrowDirection API_AVAILABLE(ios(3.2));
/// Items shown after the standard ones; nil at first.
@property (nullable, nonatomic, copy) NSArray<UIMenuItem *> *menuItems API_AVAILABLE(ios(3.2));
/// Builds the shown menu again from what the responder chain can do.
- (void)update;
/// The menu's frame in screen coordinates; empty while none shows, as no menu is drawn here.
@property (nonatomic, readonly) CGRect menuFrame;
@end

/// A custom command of the old edit menu: a title and the action sent up the responder chain.
API_DEPRECATED("UIMenuItem is deprecated. Use UIEditMenuInteraction instead.", ios(3.2, 16.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIMenuItem : NSObject
/// An item with a title and an action.
- (instancetype)initWithTitle:(NSString *)title action:(SEL)action NS_DESIGNATED_INITIALIZER;
/// The title.
@property (nonatomic, copy) NSString *title;
/// The action.
@property (nonatomic) SEL action;
@end

NS_ASSUME_NONNULL_END
