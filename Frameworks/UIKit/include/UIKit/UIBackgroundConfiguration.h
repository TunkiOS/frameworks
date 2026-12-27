#import <Foundation/Foundation.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIConfigurationColorTransformer.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIShadowProperties.h>
#import <UIKit/UIViewAnimation.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIImage, UIView, UIVisualEffect;
@protocol UIConfigurationState;

/// How a background looks: a color, a stroke, rounded corners and insets,
/// optionally an image or a view of the program's own.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos)
@interface UIBackgroundConfiguration : NSObject <NSCopying, NSSecureCoding>

/// Makes a clear background; the class factories call it.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a background from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Gives the background the values one of the factories starts with, numbered as the class factories are declared below (0 clear to 10 the sidebar header), then 11 for a button.
- (void)_compatApplyPreset:(NSInteger)preset NS_SWIFT_NAME(_compatApplyPreset(_:));

/// A view of the program's own, over the color and the image.
@property (nonatomic, strong, nullable) UIView *customView;
/// The radius of the corners.
@property (nonatomic) CGFloat cornerRadius;
/// How far the background sits inside its view.
@property (nonatomic) NSDirectionalEdgeInsets backgroundInsets;
/// The edges where the view's layout margins are added to the insets; none to start with.
@property (nonatomic) NSDirectionalRectEdge edgesAddingLayoutMarginsToBackgroundInsets;
/// The fill color; nil means the view's tint.
@property (nonatomic, strong, nullable) UIColor *backgroundColor;
/// A change made to the fill color before it is used.
@property (nonatomic, copy, nullable) UIConfigurationColorTransformer backgroundColorTransformer;
/// The fill color for a tint: the color (or the tint, when there is none) through the transformer.
- (UIColor *)resolvedBackgroundColorForTintColor:(UIColor *)tintColor;
/// A blur or vibrancy effect drawn behind.
@property (nonatomic, copy, nullable) UIVisualEffect *visualEffect;
/// A picture drawn over the color.
@property (nonatomic, strong, nullable) UIImage *image API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// How the picture is placed in the background; it is stretched to fill it to start with.
@property (nonatomic) UIViewContentMode imageContentMode API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
/// The outline's color; nil means the view's tint.
@property (nonatomic, strong, nullable) UIColor *strokeColor;
/// A change made to the outline's color before it is used.
@property (nonatomic, copy, nullable) UIConfigurationColorTransformer strokeColorTransformer;
/// The outline's color for a tint: the color (or the tint) through the transformer.
- (UIColor *)resolvedStrokeColorForTintColor:(UIColor *)tintColor;
/// The outline's width.
@property (nonatomic) CGFloat strokeWidth;
/// How far the outline sits outside the background.
@property (nonatomic) CGFloat strokeOutset;
/// The shadow under the background: always the same object, whose values are changed in place.
@property (nonatomic, readonly) UIShadowProperties *shadowProperties API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// A copy of the background for a state; a background's own values do not depend on the state.
- (instancetype)updatedConfigurationForState:(id<UIConfigurationState>)state;

@end

@interface UIBackgroundConfiguration (UIBackgroundConfigurationFactories)

/// A background with nothing drawn.
+ (instancetype)clearConfiguration API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos);
/// The backgrounds of list cells, headers and footers.
+ (instancetype)listCellConfiguration API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
+ (instancetype)listHeaderConfiguration API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
+ (instancetype)listFooterConfiguration API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
+ (instancetype)listAccompaniedSidebarCellConfiguration API_UNAVAILABLE(tvos, watchos) API_AVAILABLE(ios(14.0), macCatalyst(14.0));
+ (instancetype)listPlainCellConfiguration API_DEPRECATED_WITH_REPLACEMENT("listCellConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(watchos);
+ (instancetype)listGroupedCellConfiguration API_DEPRECATED_WITH_REPLACEMENT("listCellConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(watchos);
+ (instancetype)listSidebarCellConfiguration API_DEPRECATED_WITH_REPLACEMENT("listCellConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(watchos, tvos);
+ (instancetype)listPlainHeaderFooterConfiguration API_DEPRECATED("Use +listHeaderConfiguration or +listFooterConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(watchos);
+ (instancetype)listGroupedHeaderFooterConfiguration API_DEPRECATED("Use +listHeaderConfiguration or +listFooterConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(watchos);
+ (instancetype)listSidebarHeaderConfiguration API_DEPRECATED("Use +listHeaderConfiguration or +listFooterConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(tvos, watchos);

@end

NS_ASSUME_NONNULL_END
