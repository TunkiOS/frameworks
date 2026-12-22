#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIBarCommon.h>
#import <UIKit/UITabBarItem.h>
#import <UIKit/UIBarAppearance.h>

@class UIColor, UIImage, UITabBar;

NS_ASSUME_NONNULL_BEGIN

/// Hears about a tab bar's selection and customizing.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(watchos)
@protocol UITabBarDelegate <NSObject>
@optional
/// Called when the user selects an item.
- (void)tabBar:(UITabBar *)tabBar didSelectItem:(UITabBarItem *)item;
/// Called before customizing begins.
- (void)tabBar:(UITabBar *)tabBar willBeginCustomizingItems:(NSArray<UITabBarItem *> *)items API_UNAVAILABLE(tvos, visionos);
/// Called once customizing has begun on screen.
- (void)tabBar:(UITabBar *)tabBar didBeginCustomizingItems:(NSArray<UITabBarItem *> *)items API_UNAVAILABLE(tvos, visionos);
/// Called before customizing ends, saying whether the items changed.
- (void)tabBar:(UITabBar *)tabBar willEndCustomizingItems:(NSArray<UITabBarItem *> *)items changed:(BOOL)changed API_UNAVAILABLE(tvos, visionos);
/// Called once customizing has ended.
- (void)tabBar:(UITabBar *)tabBar didEndCustomizingItems:(NSArray<UITabBarItem *> *)items changed:(BOOL)changed API_UNAVAILABLE(tvos, visionos);
@end

/// A bar of tab items, one of them selected, usually at the bottom of a
/// screen.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(watchos)
@interface UITabBar : UIView
/// A bar with no frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A bar at a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a bar from an archive is not written yet; this stops the program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Hears about selection and customizing. Not retained.
@property (nullable, nonatomic, weak) id<UITabBarDelegate> delegate;
/// The items, nil at first; the selected item is cleared when it leaves.
@property (nullable, nonatomic, copy) NSArray<UITabBarItem *> *items;
/// The selected item. Not retained.
@property (nullable, nonatomic, weak) UITabBarItem *selectedItem;
/// Sets the items; nothing animates.
- (void)setItems:(nullable NSArray<UITabBarItem *> *)items animated:(BOOL)animated;
/// Starts letting the user rearrange the items, offering these.
- (void)beginCustomizingItems:(NSArray<UITabBarItem *> *)items API_UNAVAILABLE(tvos, visionos);
/// Stops customizing; returns whether the bar was customizing.
- (BOOL)endCustomizingAnimated:(BOOL)animated API_UNAVAILABLE(tvos, visionos);
/// Whether the user is rearranging the items.
@property (nonatomic, readonly, getter=isCustomizing) BOOL customizing API_UNAVAILABLE(tvos, visionos, watchos);
/// The tint of the selected item.
@property (null_resettable, nonatomic, strong) UIColor *tintColor API_AVAILABLE(ios(5.0));
/// The background's tint, from before appearance objects.
@property (nullable, nonatomic, strong) UIColor *barTintColor API_AVAILABLE(ios(7.0));
/// The tint of unselected items.
@property (nonatomic, readwrite, copy, nullable) UIColor *unselectedItemTintColor API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(watchos);
/// The old name of the tint.
@property (nullable, nonatomic, strong) UIColor *selectedImageTintColor API_DEPRECATED_WITH_REPLACEMENT("tintColor", ios(5.0, 8.0)) API_UNAVAILABLE(tvos) API_UNAVAILABLE(visionos, watchos);
/// The background image, from before appearance objects.
@property (nullable, nonatomic, strong) UIImage *backgroundImage API_AVAILABLE(ios(5.0));
/// An image drawn behind the selected item.
@property (nullable, nonatomic, strong) UIImage *selectionIndicatorImage API_AVAILABLE(ios(5.0));
/// The shadow image, from before appearance objects.
@property (nullable, nonatomic, strong) UIImage *shadowImage API_AVAILABLE(ios(6.0));
/// How the items are placed.
@property (nonatomic) UITabBarItemPositioning itemPositioning API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// The width of centered items; zero for the system's.
@property (nonatomic) CGFloat itemWidth API_AVAILABLE(ios(7.0));
/// The space between centered items; zero for the system's.
@property (nonatomic) CGFloat itemSpacing API_AVAILABLE(ios(7.0));
/// The look from before appearance objects.
@property (nonatomic) UIBarStyle barStyle API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(tvos);
/// Whether the background lets content show through; it does at first.
@property (nonatomic, getter=isTranslucent) BOOL translucent API_AVAILABLE(ios(7.0)) API_UNAVAILABLE(visionos);
/// The bar's look; kept as a copy.
@property (nonatomic, readwrite, copy) UITabBarAppearance *standardAppearance API_AVAILABLE(ios(13.0), tvos(13.0)) API_UNAVAILABLE(watchos);
/// The look at the scroll edge.
@property (nonatomic, readwrite, copy, nullable) UITabBarAppearance *scrollEdgeAppearance API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);

/// Code that stands in for the user tapping an item: selects it and tells
/// the delegate. Returns whether the item is one of the bar's.
- (BOOL)_compatSelectItem:(UITabBarItem *)item;
@end

NS_ASSUME_NONNULL_END
