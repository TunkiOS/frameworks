#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>
#import <UIKit/UIBarCommon.h>
#import <UIKit/UIBarButtonItem.h>
#import <UIKit/UIBarAppearance.h>

@class UIColor, UIImage;

NS_ASSUME_NONNULL_BEGIN

/// A toolbar's delegate, which may tell it where it sits.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(tvos, watchos)
@protocol UIToolbarDelegate <UIBarPositioningDelegate>
@end

/// A bar of buttons, usually at the bottom of a screen, spaced by fixed and
/// flexible space items.
NS_SWIFT_UI_ACTOR API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(tvos, watchos)
@interface UIToolbar : UIView <UIBarPositioning>
/// A bar with no frame.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// A bar at a frame.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
/// Reading a bar from an archive is not written yet; this stops the program.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// The look from before appearance objects.
@property (nonatomic) UIBarStyle barStyle API_UNAVAILABLE(tvos);
/// The items, nil at first.
@property (nullable, nonatomic, copy) NSArray<UIBarButtonItem *> *items;
/// Whether the background lets content show through; it does at first.
@property (nonatomic, assign, getter=isTranslucent) BOOL translucent API_AVAILABLE(ios(3.0));
/// Sets the items; nothing animates.
- (void)setItems:(nullable NSArray<UIBarButtonItem *> *)items animated:(BOOL)animated;
/// The tint of the items.
@property (null_resettable, nonatomic, strong) UIColor *tintColor;
/// The background's tint, from before appearance objects.
@property (nullable, nonatomic, strong) UIColor *barTintColor API_AVAILABLE(ios(7.0));
/// Sets a background image for a position and metrics.
- (void)setBackgroundImage:(nullable UIImage *)backgroundImage forToolbarPosition:(UIBarPosition)topOrBottom barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// The background image for a position and metrics, or the one for any position.
- (nullable UIImage *)backgroundImageForToolbarPosition:(UIBarPosition)topOrBottom barMetrics:(UIBarMetrics)barMetrics API_AVAILABLE(ios(5.0));
/// Sets the shadow image for a position.
- (void)setShadowImage:(nullable UIImage *)shadowImage forToolbarPosition:(UIBarPosition)topOrBottom API_AVAILABLE(ios(6.0));
/// The shadow image for a position, or the one for any position.
- (nullable UIImage *)shadowImageForToolbarPosition:(UIBarPosition)topOrBottom API_AVAILABLE(ios(6.0));
/// The bar's look; kept as a copy.
@property (nonatomic, readwrite, copy) UIToolbarAppearance *standardAppearance API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The look when compact.
@property (nonatomic, readwrite, copy, nullable) UIToolbarAppearance *compactAppearance API_AVAILABLE(ios(13.0)) API_UNAVAILABLE(watchos);
/// The look at the scroll edge.
@property (nonatomic, readwrite, copy, nullable) UIToolbarAppearance *scrollEdgeAppearance API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// The look at the scroll edge when compact.
@property (nonatomic, readwrite, copy, nullable) UIToolbarAppearance *compactScrollEdgeAppearance API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos);
/// May tell the bar where it sits. Not retained.
@property (nullable, nonatomic, weak) id<UIToolbarDelegate> delegate API_AVAILABLE(ios(7.0));
@end

NS_ASSUME_NONNULL_END
