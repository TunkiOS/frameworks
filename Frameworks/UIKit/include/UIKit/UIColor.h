#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreImage/CoreImage.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage, UITraitCollection;

/// How strongly a color stands out, from the color itself to the faintest.
typedef NS_ENUM(NSInteger, UIColorProminence) {
    /// The color as it is.
    UIColorProminencePrimary,
    /// A fainter form, for secondary content.
    UIColorProminenceSecondary,
    /// A fainter form still.
    UIColorProminenceTertiary,
    /// The faintest form.
    UIColorProminenceQuaternary,
} NS_SWIFT_NAME(UIColor.Prominence) API_AVAILABLE(visionos(2.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);

/// An immutable color in the sRGB space, or a shade of gray, with an opacity.
NS_SWIFT_SENDABLE
API_AVAILABLE(ios(2.0), macCatalyst(13.1))
@interface UIColor : NSObject <NSCopying, NSSecureCoding>

/// A color from red, green, blue and opacity, each from 0 to 1.
- (UIColor *)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A gray from 0 (black) to 1 (white), with an opacity.
- (UIColor *)initWithWhite:(CGFloat)white alpha:(CGFloat)alpha API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A color from hue, saturation, brightness and opacity, each from 0 to 1.
- (UIColor *)initWithHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A color with the components of a Core Graphics color.
- (UIColor *)initWithCGColor:(CGColorRef)cgColor API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// A color read from an archive; a system color reads back as itself.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;

/// The same as `initWithRed:green:blue:alpha:`.
+ (UIColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(red:green:blue:alpha:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The same as `initWithWhite:alpha:`.
+ (UIColor *)colorWithWhite:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(color(white:alpha:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The same as `initWithHue:saturation:brightness:alpha:`.
+ (UIColor *)colorWithHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(color(hue:saturation:brightness:alpha:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// The same as `initWithCGColor:`.
+ (UIColor *)colorWithCGColor:(CGColorRef)cgColor NS_SWIFT_NAME(color(cgColor:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A color of Display P3 components, as `initWithDisplayP3Red:green:blue:alpha:` makes it.
+ (UIColor *)colorWithDisplayP3Red:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(displayP3Red:green:blue:alpha:)) API_AVAILABLE(ios(10.0), macCatalyst(13.1));

/// The basic colors.
@property (class, nonatomic, readonly) UIColor *blackColor NS_SWIFT_NAME(black) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A gray of one third.
@property (class, nonatomic, readonly) UIColor *darkGrayColor NS_SWIFT_NAME(darkGray) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A gray of two thirds.
@property (class, nonatomic, readonly) UIColor *lightGrayColor NS_SWIFT_NAME(lightGray) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A gray of 1.
@property (class, nonatomic, readonly) UIColor *whiteColor NS_SWIFT_NAME(white) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A gray of one half.
@property (class, nonatomic, readonly) UIColor *grayColor NS_SWIFT_NAME(gray) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Full red.
@property (class, nonatomic, readonly) UIColor *redColor NS_SWIFT_NAME(red) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Full green.
@property (class, nonatomic, readonly) UIColor *greenColor NS_SWIFT_NAME(green) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Full blue.
@property (class, nonatomic, readonly) UIColor *blueColor NS_SWIFT_NAME(blue) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Full green and blue.
@property (class, nonatomic, readonly) UIColor *cyanColor NS_SWIFT_NAME(cyan) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Full red and green.
@property (class, nonatomic, readonly) UIColor *yellowColor NS_SWIFT_NAME(yellow) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Full red and blue.
@property (class, nonatomic, readonly) UIColor *magentaColor NS_SWIFT_NAME(magenta) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Full red with half green.
@property (class, nonatomic, readonly) UIColor *orangeColor NS_SWIFT_NAME(orange) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Half red with half blue.
@property (class, nonatomic, readonly) UIColor *purpleColor NS_SWIFT_NAME(purple) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Red 0.6, green 0.4, blue 0.2.
@property (class, nonatomic, readonly) UIColor *brownColor NS_SWIFT_NAME(brown) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Fully transparent.
@property (class, nonatomic, readonly) UIColor *clearColor NS_SWIFT_NAME(clear) API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// The system accent colors, in their light-appearance values.
@property (class, nonatomic, readonly) UIColor *systemRedColor NS_SWIFT_NAME(systemRed) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// System orange, in its light value.
@property (class, nonatomic, readonly) UIColor *systemOrangeColor NS_SWIFT_NAME(systemOrange) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// System yellow, in its light value.
@property (class, nonatomic, readonly) UIColor *systemYellowColor NS_SWIFT_NAME(systemYellow) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// System green, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGreenColor NS_SWIFT_NAME(systemGreen) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// System teal, in its light value.
@property (class, nonatomic, readonly) UIColor *systemTealColor NS_SWIFT_NAME(systemTeal) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// System blue, in its light value.
@property (class, nonatomic, readonly) UIColor *systemBlueColor NS_SWIFT_NAME(systemBlue) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// System indigo, in its light value.
@property (class, nonatomic, readonly) UIColor *systemIndigoColor NS_SWIFT_NAME(systemIndigo) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// System purple, in its light value.
@property (class, nonatomic, readonly) UIColor *systemPurpleColor NS_SWIFT_NAME(systemPurple) API_AVAILABLE(ios(9.0), macCatalyst(13.1));
/// System pink, in its light value.
@property (class, nonatomic, readonly) UIColor *systemPinkColor NS_SWIFT_NAME(systemPink) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The system grays, in their light-appearance values.
@property (class, nonatomic, readonly) UIColor *systemGrayColor NS_SWIFT_NAME(systemGray) API_AVAILABLE(ios(7.0), macCatalyst(13.1));
/// The second system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray2Color NS_SWIFT_NAME(systemGray2) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The third system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray3Color NS_SWIFT_NAME(systemGray3) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The fourth system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray4Color NS_SWIFT_NAME(systemGray4) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The fifth system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray5Color NS_SWIFT_NAME(systemGray5) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The sixth and lightest system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray6Color NS_SWIFT_NAME(systemGray6) API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// The newer system colors and the semantic colors. Each is dynamic: it
/// takes the value the system gives it for the light or dark style and for
/// normal or high contrast, from the current trait collection when read.
@property (class, nonatomic, readonly) UIColor *systemBrownColor NS_SWIFT_NAME(systemBrown) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The system mint, light or dark as the traits say.
@property (class, nonatomic, readonly) UIColor *systemMintColor NS_SWIFT_NAME(systemMint) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// The system cyan, light or dark as the traits say.
@property (class, nonatomic, readonly) UIColor *systemCyanColor NS_SWIFT_NAME(systemCyan) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// The tint color: the system blue.
@property (class, nonatomic, readonly) UIColor *tintColor NS_SWIFT_NAME(tintColor) API_AVAILABLE(ios(15.0), macCatalyst(15.0));
/// The color of primary text.
@property (class, nonatomic, readonly) UIColor *labelColor NS_SWIFT_NAME(label) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The color of secondary text.
@property (class, nonatomic, readonly) UIColor *secondaryLabelColor NS_SWIFT_NAME(secondaryLabel) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The color of tertiary text.
@property (class, nonatomic, readonly) UIColor *tertiaryLabelColor NS_SWIFT_NAME(tertiaryLabel) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The color of the faintest text.
@property (class, nonatomic, readonly) UIColor *quaternaryLabelColor NS_SWIFT_NAME(quaternaryLabel) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The color of links.
@property (class, nonatomic, readonly) UIColor *linkColor NS_SWIFT_NAME(link) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The color of placeholder text.
@property (class, nonatomic, readonly) UIColor *placeholderTextColor NS_SWIFT_NAME(placeholderText) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The color of thin separator lines, which lets the content show through.
@property (class, nonatomic, readonly) UIColor *separatorColor NS_SWIFT_NAME(separator) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The color of separator lines that hide what is behind.
@property (class, nonatomic, readonly) UIColor *opaqueSeparatorColor NS_SWIFT_NAME(opaqueSeparator) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The background of the main interface.
@property (class, nonatomic, readonly) UIColor *systemBackgroundColor NS_SWIFT_NAME(systemBackground) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The background of content layered on the main interface.
@property (class, nonatomic, readonly) UIColor *secondarySystemBackgroundColor NS_SWIFT_NAME(secondarySystemBackground) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The background of content layered on secondary content.
@property (class, nonatomic, readonly) UIColor *tertiarySystemBackgroundColor NS_SWIFT_NAME(tertiarySystemBackground) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The background of a grouped interface.
@property (class, nonatomic, readonly) UIColor *systemGroupedBackgroundColor NS_SWIFT_NAME(systemGroupedBackground) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The background of content layered on a grouped interface.
@property (class, nonatomic, readonly) UIColor *secondarySystemGroupedBackgroundColor NS_SWIFT_NAME(secondarySystemGroupedBackground) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The background of content layered on secondary grouped content.
@property (class, nonatomic, readonly) UIColor *tertiarySystemGroupedBackgroundColor NS_SWIFT_NAME(tertiarySystemGroupedBackground) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The fill of thin and small shapes.
@property (class, nonatomic, readonly) UIColor *systemFillColor NS_SWIFT_NAME(systemFill) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The fill of medium-sized shapes.
@property (class, nonatomic, readonly) UIColor *secondarySystemFillColor NS_SWIFT_NAME(secondarySystemFill) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The fill of large shapes.
@property (class, nonatomic, readonly) UIColor *tertiarySystemFillColor NS_SWIFT_NAME(tertiarySystemFill) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The fill of large areas holding complex content.
@property (class, nonatomic, readonly) UIColor *quaternarySystemFillColor NS_SWIFT_NAME(quaternarySystemFill) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The old grouped table background: the grouped background color.
@property (class, nonatomic, readonly) UIColor *groupTableViewBackgroundColor NS_SWIFT_NAME(groupTableViewBackground) API_DEPRECATED("", ios(2.0, 13.0), macCatalyst(13.1, 13.1));

/// A color whose value a block gives for each trait collection.
+ (UIColor *)colorWithDynamicProvider:(UIColor * (^)(UITraitCollection *traitCollection))dynamicProvider NS_SWIFT_NAME(color(dynamicProvider:)) API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// A color whose value the block gives for each trait collection.
- (UIColor *)initWithDynamicProvider:(UIColor * (^)(UITraitCollection *traitCollection))dynamicProvider API_AVAILABLE(ios(13.0), macCatalyst(13.1));
/// The fixed color this one is under a trait collection; a fixed color is itself.
- (UIColor *)resolvedColorWithTraitCollection:(UITraitCollection *)traitCollection API_AVAILABLE(ios(13.0), macCatalyst(13.1));

/// A color that fills with copies of an image, laid from the top-left of
/// the context. It has no single red, green and blue: the getters answer NO.
+ (UIColor *)colorWithPatternImage:(UIImage *)image NS_SWIFT_NAME(color(patternImage:)) API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// A color that repeats an image.
- (UIColor *)initWithPatternImage:(UIImage *)image API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// A color by name: one the program registered, else nil, as compiled asset
/// catalogs are not read here.
+ (nullable UIColor *)colorNamed:(NSString *)name NS_SWIFT_NAME(color(named:)) API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// A color registered under the name; the bundle and traits are not consulted.
+ (nullable UIColor *)colorNamed:(NSString *)name inBundle:(nullable NSBundle *)bundle compatibleWithTraitCollection:(nullable UITraitCollection *)traitCollection NS_SWIFT_NAME(color(named:in:compatibleWith:)) API_AVAILABLE(ios(11.0), macCatalyst(13.1));
/// Registers a color under a name for `colorNamed:`; nil forgets the name.
+ (void)_compatRegisterColor:(nullable UIColor *)color named:(NSString *)name;

/// Reads the red, green, blue and opacity; false if the color has no such form.
- (BOOL)getRed:(nullable CGFloat *)red green:(nullable CGFloat *)green blue:(nullable CGFloat *)blue alpha:(nullable CGFloat *)alpha API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Reads the gray level and opacity; true only for a color made as a gray.
- (BOOL)getWhite:(nullable CGFloat *)white alpha:(nullable CGFloat *)alpha API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// Reads the hue, saturation, brightness and opacity.
- (BOOL)getHue:(nullable CGFloat *)hue saturation:(nullable CGFloat *)saturation brightness:(nullable CGFloat *)brightness alpha:(nullable CGFloat *)alpha API_AVAILABLE(ios(5.0), macCatalyst(13.1));

/// The same color with another opacity.
- (UIColor *)colorWithAlphaComponent:(CGFloat)alpha API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// A Core Graphics color of the same components, owned by this color.
@property (nonatomic, readonly) CGColorRef CGColor CF_RETURNS_NOT_RETAINED API_AVAILABLE(ios(2.0), macCatalyst(13.1));

/// Makes this color the fill color of the current context.
- (void)setFill API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Makes this color the stroke color of the current context.
- (void)setStroke API_AVAILABLE(ios(2.0), macCatalyst(13.1));
/// Makes this color both the fill and the stroke color of the current context.
- (void)set API_AVAILABLE(ios(2.0), macCatalyst(13.1));

@end

/// The text colors that stay the same in light and dark appearances.
@interface UIColor (UIColorSystemColors)
/// The color of text on dark backgrounds, the same in every style.
@property (class, nonatomic, readonly) UIColor *lightTextColor NS_SWIFT_NAME(lightText) API_UNAVAILABLE(tvos, watchos);
/// Black, for text on light backgrounds.
@property (class, nonatomic, readonly) UIColor *darkTextColor NS_SWIFT_NAME(darkText) API_UNAVAILABLE(tvos, watchos);
@end

/// Colors in other spaces and ranges, archiving, and prominence.
@interface UIColor (UIColorSpacesAndCoding)

/// A color of Display P3 components, kept as the extended sRGB color that
/// shows the same.
- (UIColor *)initWithDisplayP3Red:(CGFloat)displayP3Red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha API_AVAILABLE(ios(10.0), macCatalyst(13.1));
/// A color of a Core Image color's components.
+ (UIColor *)colorWithCIColor:(CIColor *)ciColor NS_SWIFT_NAME(color(ciColor:)) API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// A color of a Core Image color's components, which keeps that color.
- (UIColor *)initWithCIColor:(CIColor *)ciColor API_AVAILABLE(ios(5.0), macCatalyst(13.1));
/// The Core Image color the color was made from; any other color raises
/// an invalid argument exception.
@property (nonatomic, readonly) CIColor *CIColor API_AVAILABLE(ios(5.0), macCatalyst(13.1));

/// A brighter-than-white color: the components in linear light times two to
/// the power of the exposure.
- (UIColor *)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha exposure:(CGFloat)exposure API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// The same as `initWithRed:green:blue:alpha:exposure:`.
+ (UIColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha exposure:(CGFloat)exposure NS_SWIFT_NAME(color(red:green:blue:alpha:exposure:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// A brighter-than-white color: the components in linear light times the
/// linear exposure, which is at least 1.
- (UIColor *)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha linearExposure:(CGFloat)linearExposure API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// The same as `initWithRed:green:blue:alpha:linearExposure:`.
+ (UIColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha linearExposure:(CGFloat)linearExposure NS_SWIFT_NAME(color(red:green:blue:alpha:linearExposure:)) API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// The same components taken against another peak white.
- (UIColor *)colorByApplyingContentHeadroom:(CGFloat)contentHeadroom API_AVAILABLE(ios(26.0), macCatalyst(26.0)) NS_SWIFT_NAME(applyingContentHeadroom(_:));
/// The linear exposure the color was made with; 1 for an ordinary color.
@property (nonatomic, readonly, assign) CGFloat linearExposure API_AVAILABLE(ios(26.0), macCatalyst(26.0));
/// The ordinary color an exposed color was made from; an ordinary color is itself.
@property (nonatomic, readonly, copy) UIColor *standardDynamicRangeColor API_AVAILABLE(ios(26.0), macCatalyst(26.0));

/// The color in a fainter form; primary is the color itself.
- (UIColor *)colorWithProminence:(UIColorProminence)prominence API_AVAILABLE(visionos(2.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);
/// The prominence the color was made with.
@property (nonatomic, readonly) UIColorProminence prominence API_AVAILABLE(visionos(2.0), ios(18.0), tvos(18.0)) API_UNAVAILABLE(watchos);

/// A short spoken name of the color, such as "dark red".
@property (nonatomic, readonly) NSString *accessibilityName API_AVAILABLE(ios(14.0), macCatalyst(14.0));

@end

/// The background colors of old systems. Deprecated before Swift, so Swift does not see them; they
/// are written in Objective-C.
@interface UIColor (UIColorLegacyBackgrounds)
/// The old scroll view texture, as a flat gray.
@property (class, nonatomic, readonly) UIColor *scrollViewTexturedBackgroundColor API_UNAVAILABLE(tvos) API_DEPRECATED("", ios(3.2, 7.0), macCatalyst(13.1, 13.1));
/// The old page-curl background, as a flat gray.
@property (class, nonatomic, readonly) UIColor *underPageBackgroundColor API_UNAVAILABLE(tvos) API_DEPRECATED("", ios(5.0, 7.0), macCatalyst(13.1, 13.1));
/// The old flipside background, as a flat dark gray.
@property (class, nonatomic, readonly) UIColor *viewFlipsideBackgroundColor API_UNAVAILABLE(tvos) API_DEPRECATED("", ios(2.0, 7.0), macCatalyst(13.1, 13.1));
@end

/// Colors passed between apps by item providers, as archives.
@interface UIColor (UINSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
@end

NS_ASSUME_NONNULL_END
