#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/NSParagraphStyle.h>
#import <UIKit/UIBackgroundConfiguration.h>
#import <UIKit/UIContentConfiguration.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor, UIFont, UIImage, UIImageSymbolConfiguration, UILayoutGuide;

/// How lines of list text line up.
typedef NS_ENUM(NSInteger, UIListContentTextAlignment) {
    /// By the writing direction.
    UIListContentTextAlignmentNatural,
    /// Centred.
    UIListContentTextAlignmentCenter,
    /// Stretched to both edges.
    UIListContentTextAlignmentJustified
} API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// How the letters of list text are cased.
typedef NS_ENUM(NSInteger, UIListContentTextTransform) {
    /// As written.
    UIListContentTextTransformNone,
    /// All capitals.
    UIListContentTextTransformUppercase,
    /// All lowercase.
    UIListContentTextTransformLowercase,
    /// Each word capitalized.
    UIListContentTextTransformCapitalized
} API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;


/// How list content's image is shown.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIListContentImageProperties : NSObject <NSCopying, NSSecureCoding>
/// The symbol configuration applied to a symbol image.
@property (nonatomic, copy, nullable) UIImageSymbolConfiguration *preferredSymbolConfiguration;
/// The image's tint; nil for the view's.
@property (nonatomic, strong, nullable) UIColor *tintColor;
/// A transformer applied to the tint.
@property (nonatomic, copy, nullable) UIConfigurationColorTransformer tintColorTransformer;
/// The tint the image is drawn in, given the view's.
- (UIColor *)resolvedTintColorForTintColor:(UIColor *)tintColor;
/// The color of the line around the image.
@property (nonatomic, strong, nullable) UIColor *strokeColor API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// A transformer applied to the stroke color.
@property (nonatomic, copy, nullable) UIConfigurationColorTransformer strokeColorTransformer API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The color the line around the image is drawn in, given the view's tint.
- (UIColor *)resolvedStrokeColorForTintColor:(UIColor *)tintColor API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The width of the line around the image.
@property (nonatomic) CGFloat strokeWidth API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// The radius of the image's rounded corners.
@property (nonatomic) CGFloat cornerRadius;
/// The largest the image is drawn; zero in a dimension leaves it free.
@property (nonatomic) CGSize maximumSize;
/// The space kept for the image, even when it is smaller.
@property (nonatomic) CGSize reservedLayoutSize;
/// Whether inverting colors for accessibility leaves the image alone.
@property (nonatomic) BOOL accessibilityIgnoresInvertColors;
@end

/// How a text of list content is shown.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIListContentTextProperties : NSObject <NSCopying, NSSecureCoding>
/// The font.
@property (nonatomic, strong) UIFont *font;
/// The color.
@property (nonatomic, strong) UIColor *color;
/// A transformer applied to the color.
@property (nonatomic, copy, nullable) UIConfigurationColorTransformer colorTransformer;
/// The color the text is drawn in.
- (UIColor *)resolvedColor;
/// How lines line up.
@property (nonatomic) UIListContentTextAlignment alignment;
/// How the text breaks and truncates.
@property (nonatomic) NSLineBreakMode lineBreakMode;
/// The most lines shown; 0 for no limit.
@property (nonatomic) NSInteger numberOfLines;
/// Whether the font shrinks to fit the width.
@property (nonatomic) BOOL adjustsFontSizeToFitWidth;
/// The smallest scale the font shrinks to.
@property (nonatomic) CGFloat minimumScaleFactor;
/// Whether letters tighten before the text truncates.
@property (nonatomic) BOOL allowsDefaultTighteningForTruncation;
/// Whether the font follows the content size category.
@property (nonatomic) BOOL adjustsFontForContentSizeCategory;
/// How the letters are cased.
@property (nonatomic) UIListContentTextTransform transform;
/// Whether pointing at truncated text shows it whole.
@property (nonatomic) BOOL showsExpansionTextWhenTruncated API_AVAILABLE(ios(16.0), macCatalyst(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
@end

/// The content of a list row, header or footer: an image, a text and a secondary text.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIListContentConfiguration : NSObject <UIContentConfiguration, NSSecureCoding>
/// Makes a cell's content; the class factories start from it.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a configuration from a keyed archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Gives the configuration a factory's starting values, by the factory's place in the
/// `UIListContentConfigurationFactories` category.
- (void)_compatApplyStyle:(NSInteger)style;

/// The image, or nil.
@property (nonatomic, strong, nullable) UIImage *image;
/// How the image is shown.
@property (nonatomic, readonly) UIListContentImageProperties *imageProperties;
/// The text; setting it clears the attributed text.
@property (nonatomic, copy, nullable) NSString *text;
/// The attributed text; setting it clears the text.
@property (nonatomic, copy, nullable) NSAttributedString *attributedText;
/// How the text is shown.
@property (nonatomic, readonly) UIListContentTextProperties *textProperties;
/// The secondary text; setting it clears the secondary attributed text.
@property (nonatomic, copy, nullable) NSString *secondaryText;
/// The secondary attributed text; setting it clears the secondary text.
@property (nonatomic, copy, nullable) NSAttributedString *secondaryAttributedText;
/// How the secondary text is shown.
@property (nonatomic, readonly) UIListContentTextProperties *secondaryTextProperties;
/// The axes along which the superview's margins are kept.
@property (nonatomic) UIAxis axesPreservingSuperviewLayoutMargins;
/// The margins around the content.
@property (nonatomic) NSDirectionalEdgeInsets directionalLayoutMargins;
/// Whether the texts go side by side when they fit.
@property (nonatomic) BOOL prefersSideBySideTextAndSecondaryText;
/// The space between the image and the texts.
@property (nonatomic) CGFloat imageToTextPadding;
/// The space between the texts side by side.
@property (nonatomic) CGFloat textToSecondaryTextHorizontalPadding;
/// The space between the texts stacked.
@property (nonatomic) CGFloat textToSecondaryTextVerticalPadding;
/// The opacity of the content.
@property (nonatomic) CGFloat alpha API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@end

@interface UIListContentConfiguration (UIListContentConfigurationFactories)
/// A cell's content.
+ (instancetype)cellConfiguration API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// A cell's content with the secondary text close below the text.
+ (instancetype)subtitleCellConfiguration API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// A cell's content with the secondary text at the trailing edge.
+ (instancetype)valueCellConfiguration API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// A section header's content.
+ (instancetype)headerConfiguration API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// A section footer's content.
+ (instancetype)footerConfiguration API_AVAILABLE(ios(18.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
/// A prominent inset grouped header's content.
+ (instancetype)prominentInsetGroupedHeaderConfiguration API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// An extra prominent inset grouped header's content.
+ (instancetype)extraProminentInsetGroupedHeaderConfiguration API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(tvos, watchos);
/// An accompanied sidebar cell's content.
+ (instancetype)accompaniedSidebarCellConfiguration API_UNAVAILABLE(tvos, watchos) API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// An accompanied sidebar cell's content with a secondary text.
+ (instancetype)accompaniedSidebarSubtitleCellConfiguration API_UNAVAILABLE(tvos, watchos) API_AVAILABLE(ios(14.0), macCatalyst(14.0));
/// A sidebar cell's content.
+ (instancetype)sidebarCellConfiguration API_DEPRECATED_WITH_REPLACEMENT("cellConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(tvos, watchos);
/// A sidebar cell's content with a secondary text.
+ (instancetype)sidebarSubtitleCellConfiguration API_DEPRECATED_WITH_REPLACEMENT("subtitleCellConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(tvos, watchos);
/// A plain list's header content.
+ (instancetype)plainHeaderConfiguration API_DEPRECATED_WITH_REPLACEMENT("headerConfiguration", ios(14.0, 18.0), tvos(14.0, 18.0)) API_UNAVAILABLE(watchos);
/// A plain list's footer content.
+ (instancetype)plainFooterConfiguration API_DEPRECATED_WITH_REPLACEMENT("footerConfiguration", ios(14.0, 18.0), tvos(14.0, 18.0)) API_UNAVAILABLE(watchos);
/// A grouped list's header content.
+ (instancetype)groupedHeaderConfiguration API_DEPRECATED_WITH_REPLACEMENT("headerConfiguration", ios(14.0, 18.0), tvos(14.0, 18.0)) API_UNAVAILABLE(watchos);
/// A grouped list's footer content.
+ (instancetype)groupedFooterConfiguration API_DEPRECATED_WITH_REPLACEMENT("footerConfiguration", ios(14.0, 18.0), tvos(14.0, 18.0)) API_UNAVAILABLE(watchos);
/// A sidebar header's content.
+ (instancetype)sidebarHeaderConfiguration API_DEPRECATED_WITH_REPLACEMENT("headerConfiguration", ios(14.0, 18.0)) API_UNAVAILABLE(tvos, watchos);
@end

/// The view that shows list content.
API_AVAILABLE(ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIListContentView : UIView <UIContentView>
/// Makes a view showing a configuration.
- (instancetype)initWithConfiguration:(UIListContentConfiguration *)configuration NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;
/// Makes a view showing a cell's empty content; nothing is read from the archive yet.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The content shown, a list content configuration; a copy is kept. The property is the
/// `UIContentView` protocol's, whose type is wider than the system's narrowing to list content.
/// A guide over the text while it is shown, else nil.
@property (nonatomic, strong, readonly, nullable) UILayoutGuide *textLayoutGuide;
/// A guide over the secondary text while it is shown, else nil.
@property (nonatomic, strong, readonly, nullable) UILayoutGuide *secondaryTextLayoutGuide;
/// A guide over the image while it is shown, else nil.
@property (nonatomic, strong, readonly, nullable) UILayoutGuide *imageLayoutGuide;
@end

NS_ASSUME_NONNULL_END
