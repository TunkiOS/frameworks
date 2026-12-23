#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIBarButtonItem.h>
#import <UIKit/UIInterface.h>
#import <UIKit/UIViewAnimation.h>

@class UIColor, UIImage, UIBlurEffect;

NS_ASSUME_NONNULL_BEGIN

/// The look of a bar's background and shadow, given to a bar or a
/// navigation item. Bars and items keep copies of what they are given.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface UIBarAppearance : NSObject <NSCopying>
/// An appearance for the current device's idiom, with no background at all.
- (instancetype)init;
/// An appearance for an idiom (`UIUserInterfaceIdiom`).
- (instancetype)initWithIdiom:(UIUserInterfaceIdiom)idiom NS_DESIGNATED_INITIALIZER;
/// The idiom it was made for.
@property (nonatomic, readonly, assign) UIUserInterfaceIdiom idiom;
/// An appearance with another one's values; those of a subclass are
/// taken when the other is of the same class.
- (instancetype)initWithBarAppearance:(UIBarAppearance *)barAppearance NS_DESIGNATED_INITIALIZER;
/// Reading an appearance from an archive is not written yet; this stops the program.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A copy of the same class with the same values.
- (instancetype)copy;

/// The system's background: a blur with a hairline shadow.
- (void)configureWithDefaultBackground;
/// The system background color with a hairline shadow.
- (void)configureWithOpaqueBackground;
/// No background and no shadow.
- (void)configureWithTransparentBackground;

/// The blur behind the bar.
@property (nonatomic, readwrite, copy, nullable) UIBlurEffect *backgroundEffect;
/// The color over the blur.
@property (nonatomic, readwrite, copy, nullable) UIColor *backgroundColor;
/// An image over the color.
@property (nonatomic, readwrite, strong, nullable) UIImage *backgroundImage;
/// How the background image fills the bar (`UIViewContentMode`).
@property (nonatomic, readwrite, assign) UIViewContentMode backgroundImageContentMode;
/// The shadow's color.
@property (nonatomic, readwrite, copy, nullable) UIColor *shadowColor;
/// An image for the shadow, tinted by its color when it is a template.
@property (nonatomic, readwrite, strong, nullable) UIImage *shadowImage;
/// The interface style the bar's contents use (`UIUserInterfaceStyle`).
@property (nonatomic, readwrite, assign) UIUserInterfaceStyle overrideUserInterfaceStyle API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(watchos, tvos);
@end

/// The look of a bar button item in one control state.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface UIBarButtonItemStateAppearance : NSObject
/// A look with no attributes; item appearances make their own.
- (instancetype)init;
/// The title's text attributes.
@property (nonatomic, readwrite, copy) NSDictionary<NSAttributedStringKey, id> *titleTextAttributes;
/// How far the title moves.
@property (nonatomic, readwrite, assign) UIOffset titlePositionAdjustment;
/// The item's background image.
@property (nonatomic, readwrite, strong, nullable) UIImage *backgroundImage;
/// How far the background image moves.
@property (nonatomic, readwrite, assign) UIOffset backgroundImagePositionAdjustment;
@end

/// The look of a style of bar button item, for each control state.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface UIBarButtonItemAppearance : NSObject <NSCopying>
/// The look of plain items.
- (instancetype)init;
/// The look of items of a style.
- (instancetype)initWithStyle:(UIBarButtonItemStyle)style NS_DESIGNATED_INITIALIZER;
/// Reading an appearance from an archive is not written yet; this stops the program.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A copy with copies of the state appearances.
- (instancetype)copy;
/// Puts back the system's look for a style.
- (void)configureWithDefaultForStyle:(UIBarButtonItemStyle)style;
/// The look when enabled.
@property (nonatomic, readonly, strong) UIBarButtonItemStateAppearance *normal;
/// The look while pressed.
@property (nonatomic, readonly, strong) UIBarButtonItemStateAppearance *highlighted;
/// The look when disabled.
@property (nonatomic, readonly, strong) UIBarButtonItemStateAppearance *disabled;
/// The look with focus.
@property (nonatomic, readonly, strong) UIBarButtonItemStateAppearance *focused;
@end

/// A navigation bar's look: the background, the title and the buttons.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface UINavigationBarAppearance : UIBarAppearance
/// The title's text attributes.
@property (nonatomic, readwrite, copy) NSDictionary<NSAttributedStringKey, id> *titleTextAttributes;
/// How far the title moves.
@property (nonatomic, readwrite, assign) UIOffset titlePositionAdjustment;
/// The subtitle's text attributes.
@property (nonatomic, readwrite, copy) NSDictionary<NSAttributedStringKey, id> *subtitleTextAttributes API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos);
/// The large title's text attributes.
@property (nonatomic, readwrite, copy) NSDictionary<NSAttributedStringKey, id> *largeTitleTextAttributes;
/// The large subtitle's text attributes.
@property (nonatomic, readwrite, copy) NSDictionary<NSAttributedStringKey, id> *largeSubtitleTextAttributes API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(visionos) API_UNAVAILABLE(tvos, watchos);
/// The look of plain items; setting one keeps a copy.
@property (nonatomic, readwrite, copy) UIBarButtonItemAppearance *buttonAppearance;
/// The look of prominent items; the same object as the done appearance.
@property (nonatomic, readwrite, copy) UIBarButtonItemAppearance *prominentButtonAppearance;
/// The look of the back button.
@property (nonatomic, readwrite, copy) UIBarButtonItemAppearance *backButtonAppearance;
/// The back button's chevron.
@property (nonatomic, readonly, strong) UIImage *backIndicatorImage;
/// The mask the title slides under during a transition.
@property (nonatomic, readonly, strong) UIImage *backIndicatorTransitionMaskImage;
/// Sets the chevron and its mask; with either nil, both go back to the system's.
- (void)setBackIndicatorImage:(nullable UIImage *)backIndicatorImage transitionMaskImage:(nullable UIImage *)backIndicatorTransitionMaskImage;
/// The old name of the prominent button appearance.
@property (nonatomic, readwrite, copy) UIBarButtonItemAppearance *doneButtonAppearance API_DEPRECATED_WITH_REPLACEMENT("prominentButtonAppearance", ios(13.0, 26.0), tvos(13.0, 26.0)) API_UNAVAILABLE(watchos);
@end

/// A toolbar's look: the background and the buttons.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos)
@interface UIToolbarAppearance : UIBarAppearance
/// The look of plain items.
@property (nonatomic, readwrite, copy) UIBarButtonItemAppearance *buttonAppearance;
/// The look of prominent items; the same object as the done appearance.
@property (nonatomic, readwrite, copy) UIBarButtonItemAppearance *prominentButtonAppearance API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos);
/// The old name of the prominent button appearance.
@property (nonatomic, readwrite, copy) UIBarButtonItemAppearance *doneButtonAppearance API_DEPRECATED_WITH_REPLACEMENT("prominentButtonAppearance", ios(13.0, 26.0), tvos(13.0, 26.0)) API_UNAVAILABLE(watchos);
@end

/// How a tab bar places its items.
typedef NS_ENUM(NSInteger, UITabBarItemPositioning) {
    /// Filling the bar on a compact width, centered on a regular one.
    UITabBarItemPositioningAutomatic,
    /// Sharing the bar's width.
    UITabBarItemPositioningFill,
    /// Side by side in the middle of the bar.
    UITabBarItemPositioningCentered,
} API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITabBar.ItemPositioning);

/// How a tab bar item is laid out: its title under its icon, beside it, or
/// beside it in a compact bar.
typedef NS_ENUM(NSInteger, UITabBarItemAppearanceStyle) {
    /// The title under the icon.
    UITabBarItemAppearanceStyleStacked,
    /// The title beside the icon.
    UITabBarItemAppearanceStyleInline,
    /// The title beside the icon, in a compact bar.
    UITabBarItemAppearanceStyleCompactInline,
} API_UNAVAILABLE(watchos) NS_SWIFT_NAME(UITabBarItemAppearance.Style);

/// The look of a tab bar item in one state.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface UITabBarItemStateAppearance : NSObject
/// A look with no attributes; item appearances make their own.
- (instancetype)init;
/// The title's text attributes.
@property (nonatomic, readwrite, copy) NSDictionary<NSAttributedStringKey, id> *titleTextAttributes;
/// How far the title moves.
@property (nonatomic, readwrite, assign) UIOffset titlePositionAdjustment;
/// The icon's color, nil for the system's.
@property (nonatomic, readwrite, copy, nullable) UIColor *iconColor;
/// How far the badge moves.
@property (nonatomic, readwrite, assign) UIOffset badgePositionAdjustment;
/// The badge's fill.
@property (nonatomic, readwrite, copy, nullable) UIColor *badgeBackgroundColor;
/// The badge text's attributes.
@property (nonatomic, readwrite, copy) NSDictionary<NSAttributedStringKey, id> *badgeTextAttributes;
/// How far the badge's text moves.
@property (nonatomic, readwrite, assign) UIOffset badgeTitlePositionAdjustment;
@end

/// The look of tab bar items of a layout, in each state.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface UITabBarItemAppearance : NSObject <NSCopying>
/// The look of stacked items.
- (instancetype)init;
/// The look of items of a layout style.
- (instancetype)initWithStyle:(UITabBarItemAppearanceStyle)style NS_DESIGNATED_INITIALIZER;
/// Reading an appearance from an archive is not written yet; this stops the program.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A copy with copies of the state appearances.
- (instancetype)copy;
/// Puts back the system's look for a style.
- (void)configureWithDefaultForStyle:(UITabBarItemAppearanceStyle)style;
/// The look of an unselected item.
@property (nonatomic, readonly, strong) UITabBarItemStateAppearance *normal;
/// The look of the selected item.
@property (nonatomic, readonly, strong) UITabBarItemStateAppearance *selected;
/// The look of a disabled item.
@property (nonatomic, readonly, strong) UITabBarItemStateAppearance *disabled;
/// The look of an item with focus.
@property (nonatomic, readonly, strong) UITabBarItemStateAppearance *focused;
@end

/// A tab bar's look: the background, the items in each layout and the
/// selection indicator.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos)
@interface UITabBarAppearance : UIBarAppearance
/// The look of stacked items.
@property (nonatomic, readwrite, copy) UITabBarItemAppearance *stackedLayoutAppearance;
/// The look of inline items.
@property (nonatomic, readwrite, copy) UITabBarItemAppearance *inlineLayoutAppearance;
/// The look of compact inline items.
@property (nonatomic, readwrite, copy) UITabBarItemAppearance *compactInlineLayoutAppearance;
/// The selection indicator's tint.
@property (nonatomic, readwrite, copy, nullable) UIColor *selectionIndicatorTintColor;
/// The selection indicator's image.
@property (nonatomic, readwrite, strong, nullable) UIImage *selectionIndicatorImage;
/// How stacked items are placed.
@property (nonatomic, readwrite, assign) UITabBarItemPositioning stackedItemPositioning;
/// The width of centered stacked items; zero for the system's.
@property (nonatomic, readwrite, assign) CGFloat stackedItemWidth;
/// The spacing of centered stacked items; zero for the system's.
@property (nonatomic, readwrite, assign) CGFloat stackedItemSpacing;
@end

NS_ASSUME_NONNULL_END
