#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <UIKit/UIView.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIButton.h>
#import <UIKit/NSParagraphStyle.h>
#import <UIKit/UIBackgroundConfiguration.h>
#import <UIKit/UIContentConfiguration.h>

NS_ASSUME_NONNULL_BEGIN

@class UIAction, UIButtonConfiguration, UIColor, UIFont, UIImage, UIImageSymbolConfiguration, UIMenu, UITraitCollection;

/// How the parts of a content-unavailable view line up.
typedef NS_ENUM(NSInteger, UIContentUnavailableAlignment) {
    /// Centred.
    UIContentUnavailableAlignmentCenter,
    /// Along the leading margin.
    UIContentUnavailableAlignmentNatural
} API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT;

/// How a content-unavailable view shows its image.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIContentUnavailableImageProperties : NSObject <NSCopying, NSSecureCoding>
/// The symbol configuration applied to a symbol image.
@property (nonatomic, copy, nullable) UIImageSymbolConfiguration *preferredSymbolConfiguration;
/// The image's tint; nil for the view's.
@property (nonatomic, strong, nullable) UIColor *tintColor;
/// The radius of the image's corners.
@property (nonatomic) CGFloat cornerRadius;
/// The largest size the image is shown at; zero for no limit.
@property (nonatomic) CGSize maximumSize;
/// Whether the image keeps its colors when colors are inverted.
@property (nonatomic) BOOL accessibilityIgnoresInvertColors;
@end

/// How a content-unavailable view shows a text.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIContentUnavailableTextProperties : NSObject <NSCopying, NSSecureCoding>
/// The text's font.
@property (nonatomic, strong) UIFont *font;
/// The text's color.
@property (nonatomic, strong) UIColor *color;
/// How lines too long for the width end.
@property (nonatomic) NSLineBreakMode lineBreakMode;
/// The most lines shown; 0 for no limit.
@property (nonatomic) NSInteger numberOfLines;
/// Whether the font shrinks for the text to fit.
@property (nonatomic) BOOL adjustsFontSizeToFitWidth;
/// The smallest share of the font size the text shrinks to.
@property (nonatomic) CGFloat minimumScaleFactor;
/// Whether letters may be drawn closer before the text is cut.
@property (nonatomic) BOOL allowsDefaultTighteningForTruncation;
@end

/// How a content-unavailable view shows a button.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIContentUnavailableButtonProperties : NSObject <NSCopying, NSSecureCoding>
/// The action the button sends when tapped.
@property (nonatomic, copy, nullable) UIAction *primaryAction;
/// The menu the button shows.
@property (nonatomic, copy, nullable) UIMenu *menu;
/// Whether the button can be tapped.
@property (nonatomic, getter=isEnabled) BOOL enabled;
/// What the button does, as its look shows it.
@property (nonatomic) UIButtonRole role;
@end

/// A description of what to show while there is no content: an image, two texts and two buttons.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIContentUnavailableConfiguration : NSObject <UIContentConfiguration, NSSecureCoding>
/// Makes a configuration with the values of a style: 0 empty, 1 loading, 2 search; the class factories call it.
- (instancetype)initWithCompatStyle:(NSInteger)style NS_DESIGNATED_INITIALIZER;
/// Reads a configuration from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The image shown above the text.
@property (nonatomic, strong, nullable) UIImage *image;
/// How the image is shown.
@property (nonatomic, readonly) UIContentUnavailableImageProperties *imageProperties;
/// The main text.
@property (nonatomic, copy, nullable) NSString *text;
/// The main text with attributes; setting it replaces the plain text.
@property (nonatomic, copy, nullable) NSAttributedString *attributedText;
/// How the main text is shown.
@property (nonatomic, readonly) UIContentUnavailableTextProperties *textProperties;
/// The text under the main text.
@property (nonatomic, copy, nullable) NSString *secondaryText;
/// The secondary text with attributes; setting it replaces the plain secondary text.
@property (nonatomic, copy, nullable) NSAttributedString *secondaryAttributedText;
/// How the secondary text is shown.
@property (nonatomic, readonly) UIContentUnavailableTextProperties *secondaryTextProperties;
/// The button under the texts; shown when it has a title, an image or an action.
@property (nonatomic, strong) UIButtonConfiguration *button;
/// The button's action, menu, state and role.
@property (nonatomic, readonly) UIContentUnavailableButtonProperties *buttonProperties;
/// The button under the first one.
@property (nonatomic, strong) UIButtonConfiguration *secondaryButton;
/// The second button's action, menu, state and role.
@property (nonatomic, readonly) UIContentUnavailableButtonProperties *secondaryButtonProperties;
/// How the parts line up.
@property (nonatomic) UIContentUnavailableAlignment alignment;
/// The axes along which the view keeps its superview's margins when they are larger.
@property (nonatomic) UIAxis axesPreservingSuperviewLayoutMargins;
/// The margins around the parts.
@property (nonatomic) NSDirectionalEdgeInsets directionalLayoutMargins;
/// The space between the image and the text.
@property (nonatomic) CGFloat imageToTextPadding;
/// The space between the text and the secondary text.
@property (nonatomic) CGFloat textToSecondaryTextPadding;
/// The space between the texts and the first button.
@property (nonatomic) CGFloat textToButtonPadding;
/// The space between the two buttons.
@property (nonatomic) CGFloat buttonToSecondaryButtonPadding;
/// The background behind the parts.
@property (nonatomic, strong) UIBackgroundConfiguration *background;
@end

/// A description of what to show while there is no content, as the class factories give it.
@interface UIContentUnavailableConfiguration (UIContentUnavailableConfigurationFactories)
/// No image or texts, for a place with no content.
+ (instancetype)emptyConfiguration API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A spinning indicator over "Loading…", for content on its way.
+ (instancetype)loadingConfiguration API_AVAILABLE(ios(17.0), macCatalyst(17.0));
/// A magnifying glass over "No Results", for a search that found nothing.
+ (instancetype)searchConfiguration API_AVAILABLE(ios(17.0), macCatalyst(17.0));
@end

/// The state a content-unavailable configuration updates itself for: traits and the search text.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR NS_REFINED_FOR_SWIFT
@interface UIContentUnavailableConfigurationState : NSObject <UIConfigurationState>
/// Makes a state with a trait collection and no search text.
- (instancetype)initWithTraitCollection:(UITraitCollection *)traitCollection NS_DESIGNATED_INITIALIZER;
/// Reads a state from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The view's traits.
@property (nonatomic, strong) UITraitCollection *traitCollection;
/// The text searched for, when there is a search.
@property (nonatomic, strong, nullable) NSString *searchText;
@end

/// A view that shows a content-unavailable configuration, in a scroll view of its own.
API_AVAILABLE(ios(17.0), tvos(17.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIContentUnavailableView : UIView <UIContentView>
/// Makes a view showing a configuration.
- (instancetype)initWithConfiguration:(UIContentUnavailableConfiguration *)configuration NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;
/// Makes a view showing an empty configuration.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
/// The configuration shown.
@property (nonatomic, copy) UIContentUnavailableConfiguration *configuration NS_REFINED_FOR_SWIFT;
/// Whether the parts scroll when they do not fit; off at first.
@property (nonatomic, getter=isScrollEnabled) BOOL scrollEnabled;
@end

NS_ASSUME_NONNULL_END
