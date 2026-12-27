#import <Foundation/Foundation.h>
#import <UIKit/UIEdgeInsets.h>
#import <UIKit/UIBackgroundConfiguration.h>
#import <UIKit/UIStringDrawing.h>
#import <UIKit/UIGeometry.h>

NS_ASSUME_NONNULL_BEGIN

@class UIButton, UIColor, UIImage, UIImageSymbolConfiguration, UISymbolContentTransition;

/// A block that changes text attributes, such as a title's font or color.
typedef NSDictionary<NSAttributedStringKey, id> *_Nonnull (^UIConfigurationTextAttributesTransformer)(NSDictionary<NSAttributedStringKey, id> *textAttributes) NS_REFINED_FOR_SWIFT API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);

/// How big a configured button is.
typedef NS_ENUM(NSInteger, UIButtonConfigurationSize) {
    UIButtonConfigurationSizeMedium,
    UIButtonConfigurationSizeSmall,
    UIButtonConfigurationSizeMini,
    UIButtonConfigurationSizeLarge,
} API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// Where a title and subtitle line up with each other.
typedef NS_ENUM(NSInteger, UIButtonConfigurationTitleAlignment) {
    UIButtonConfigurationTitleAlignmentAutomatic,
    UIButtonConfigurationTitleAlignmentLeading,
    UIButtonConfigurationTitleAlignmentCenter,
    UIButtonConfigurationTitleAlignmentTrailing,
} API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// How round a configured button's corners are.
typedef NS_ENUM(NSInteger, UIButtonConfigurationCornerStyle) {
    /// The background's own corner radius, as it is.
    UIButtonConfigurationCornerStyleFixed = -1,
    /// A radius that follows the button's size.
    UIButtonConfigurationCornerStyleDynamic,
    UIButtonConfigurationCornerStyleSmall,
    UIButtonConfigurationCornerStyleMedium,
    UIButtonConfigurationCornerStyleLarge,
    /// Half the height: round ends.
    UIButtonConfigurationCornerStyleCapsule,
} API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// How a configured button looks in the Mac idiom.
typedef NS_ENUM(NSInteger, UIButtonConfigurationMacIdiomStyle) {
    UIButtonConfigurationMacIdiomStyleAutomatic,
    UIButtonConfigurationMacIdiomStyleBordered,
    UIButtonConfigurationMacIdiomStyleBorderless,
    UIButtonConfigurationMacIdiomStyleBorderlessTinted,
} API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// The mark a button shows when it has a menu.
typedef NS_ENUM(NSInteger, UIButtonConfigurationIndicator) {
    UIButtonConfigurationIndicatorAutomatic,
    UIButtonConfigurationIndicatorNone,
    UIButtonConfigurationIndicatorPopup,
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// Everything about how a button looks: its style, colors, title, subtitle,
/// image and their placement. A button copies the configuration it is given
/// and resolves it for its state.
NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos)
@interface UIButtonConfiguration : NSObject <NSCopying, NSSecureCoding>

/// Makes a plain configuration; the class factories call it.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a configuration from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Gives the configuration the values a style starts with, in the order of the factories from 0, plain.
- (void)_compatApplyStyle:(NSInteger)style NS_SWIFT_NAME(_compatApplyStyle(_:));

/// A copy with the colors the button's state, tint and style call for.
- (instancetype)updatedConfigurationForButton:(UIButton *)button;

/// The background drawn behind the content.
@property (nonatomic, readwrite, strong) UIBackgroundConfiguration *background;
/// How round the corners are.
@property (nonatomic, readwrite, assign) UIButtonConfigurationCornerStyle cornerStyle;
/// How big the button is.
@property (nonatomic, readwrite, assign) UIButtonConfigurationSize buttonSize;
/// How the button looks in the Mac idiom.
@property (nonatomic, readwrite, assign) UIButtonConfigurationMacIdiomStyle macIdiomStyle;
/// The color of the title and image; nil lets the style choose.
@property (nonatomic, readwrite, strong, nullable) UIColor *baseForegroundColor;
/// The color behind the content; nil lets the style choose.
@property (nonatomic, readwrite, strong, nullable) UIColor *baseBackgroundColor;
/// The picture shown with the title.
@property (nonatomic, readwrite, strong, nullable) UIImage *image;
/// A change made to the image's color before it is used.
@property (nonatomic, readwrite, copy, nullable) UIConfigurationColorTransformer imageColorTransformer;
/// The symbol configuration given to a symbol image.
@property (nonatomic, readwrite, copy, nullable) UIImageSymbolConfiguration *preferredSymbolConfigurationForImage;
/// Whether a spinner takes the image's place.
@property (nonatomic, readwrite, assign) BOOL showsActivityIndicator;
/// A change made to the spinner's color before it is used.
@property (nonatomic, readwrite, copy, nullable) UIConfigurationColorTransformer activityIndicatorColorTransformer;
/// The title; setting it replaces the attributed title.
@property (nonatomic, readwrite, copy, nullable) NSString *title;
/// The title with attributes; setting it replaces the plain title.
@property (nonatomic, readwrite, copy, nullable) NSAttributedString *attributedTitle;
/// A change made to the title's attributes before it is drawn.
@property (nonatomic, readwrite, copy, nullable) UIConfigurationTextAttributesTransformer titleTextAttributesTransformer;
/// How a title too long for the button is cut.
@property (nonatomic, readwrite, assign) NSLineBreakMode titleLineBreakMode;
/// The line under the title; setting it replaces the attributed subtitle.
@property (nonatomic, readwrite, copy, nullable) NSString *subtitle;
/// The subtitle with attributes; setting it replaces the plain subtitle.
@property (nonatomic, readwrite, copy, nullable) NSAttributedString *attributedSubtitle;
/// A change made to the subtitle's attributes before it is drawn.
@property (nonatomic, readwrite, copy, nullable) UIConfigurationTextAttributesTransformer subtitleTextAttributesTransformer;
/// How a subtitle too long for the button is cut.
@property (nonatomic, readwrite, assign) NSLineBreakMode subtitleLineBreakMode;
/// The mark shown for a menu.
@property (nonatomic, readwrite, assign) UIButtonConfigurationIndicator indicator API_AVAILABLE(ios(16.0));
/// A change made to the mark's color before it is used.
@property (nonatomic, readwrite, copy, nullable) UIConfigurationColorTransformer indicatorColorTransformer API_AVAILABLE(ios(16.0));
/// How a symbol image gives way to the next one; kept, as symbol transitions are not drawn.
@property (nonatomic, readwrite, strong, nullable) UISymbolContentTransition *symbolContentTransition API_AVAILABLE(ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// The space around the content.
@property (nonatomic, readwrite, assign) NSDirectionalEdgeInsets contentInsets;
/// Brings back the content insets of the button size.
- (void)setDefaultContentInsets;
/// Which side of the titles the image is on.
@property (nonatomic, readwrite, assign) NSDirectionalRectEdge imagePlacement;
/// The space between the image and the titles.
@property (nonatomic, readwrite, assign) CGFloat imagePadding;
/// The space between the title and the subtitle.
@property (nonatomic, readwrite, assign) CGFloat titlePadding;
/// Where the title and subtitle line up.
@property (nonatomic, readwrite, assign) UIButtonConfigurationTitleAlignment titleAlignment;
/// Whether a selected button changes its colors for the selection.
@property (nonatomic, readwrite, assign) BOOL automaticallyUpdateForSelection;

@end

@interface UIButtonConfiguration (UIButtonConfigurationFactories)

/// The styles a configuration can start from.
+ (instancetype)plainButtonConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
+ (instancetype)tintedButtonConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
+ (instancetype)grayButtonConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
+ (instancetype)filledButtonConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
+ (instancetype)borderlessButtonConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
+ (instancetype)borderedButtonConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
+ (instancetype)borderedTintedButtonConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
+ (instancetype)borderedProminentButtonConfiguration API_AVAILABLE(ios(15.0), tvos(15.0)) API_UNAVAILABLE(watchos);
+ (instancetype)glassButtonConfiguration API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
+ (instancetype)prominentGlassButtonConfiguration API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
+ (instancetype)clearGlassButtonConfiguration API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);
+ (instancetype)prominentClearGlassButtonConfiguration API_AVAILABLE(ios(26.0), tvos(26.0)) API_UNAVAILABLE(watchos, visionos);

@end

NS_ASSUME_NONNULL_END
