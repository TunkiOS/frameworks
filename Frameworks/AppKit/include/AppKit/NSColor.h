#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSCell.h>
#import <AppKit/NSPasteboard.h>
@class NSColorSpace, NSImage, NSBundle;
@class NSAppearance;
typedef NSString * NSColorName NS_SWIFT_BRIDGED_TYPEDEF;

NS_ASSUME_NONNULL_BEGIN

/// How a color is described: by its components in a color space, by a
/// pattern image, or by name in a catalog of system colors.
typedef NS_ENUM(NSInteger, NSColorType) {
    /// A color space and its numeric components.
    NSColorTypeComponentBased,
    /// A tiled image.
    NSColorTypePattern,
    /// A name in a catalog; the system colors are these.
    NSColorTypeCatalog,
} NS_SWIFT_NAME(NSColor.ColorType);

/// The name of a color space, as the older color API gives it.
typedef NSString * NSColorSpaceName NS_TYPED_EXTENSIBLE_ENUM;

extern NSColorSpaceName NSCalibratedRGBColorSpace NS_SWIFT_NAME(NSColorSpaceName.calibratedRGB);
extern NSColorSpaceName NSDeviceRGBColorSpace NS_SWIFT_NAME(NSColorSpaceName.deviceRGB);
extern NSColorSpaceName NSCalibratedWhiteColorSpace NS_SWIFT_NAME(NSColorSpaceName.calibratedWhite);
extern NSColorSpaceName NSDeviceWhiteColorSpace NS_SWIFT_NAME(NSColorSpaceName.deviceWhite);
extern NSColorSpaceName NSDeviceCMYKColorSpace NS_SWIFT_NAME(NSColorSpaceName.deviceCMYK);
extern NSColorSpaceName NSNamedColorSpace NS_SWIFT_NAME(NSColorSpaceName.named);
extern NSColorSpaceName NSPatternColorSpace NS_SWIFT_NAME(NSColorSpaceName.pattern);
extern NSColorSpaceName NSCustomColorSpace NS_SWIFT_NAME(NSColorSpaceName.custom);
extern NSColorSpaceName NSCalibratedBlackColorSpace NS_SWIFT_NAME(NSColorSpaceName.calibratedBlack);
extern NSColorSpaceName NSDeviceBlackColorSpace NS_SWIFT_NAME(NSColorSpaceName.deviceBlack);
extern NSNotificationName NSSystemColorsDidChangeNotification;

typedef NS_ENUM(NSInteger, NSColorSystemEffect) {
    NSColorSystemEffectNone,
    NSColorSystemEffectPressed,
    NSColorSystemEffectDeepPressed,
    NSColorSystemEffectDisabled,
    NSColorSystemEffectRollover,
} API_AVAILABLE(macos(10.14));

/// A color: a set of components in one of a few color spaces (sRGB, Display
/// P3, calibrated or device RGB, a gray scale, device CMYK), or a named system
/// color. The system colors are catalog colors; each resolves against the current drawing appearance, and asking for its
/// components with colorUsingType: gives that value in sRGB. The standard colors and the
/// system colors are shared objects. Drawing is not done here: setting a
/// color records it in the current graphics state.
NS_SWIFT_UI_ACTOR API_UNAVAILABLE(macCatalyst)
@interface NSColor : NSObject <NSCopying, NSSecureCoding>

/// Makes a color with no usable value: opaque black in the generic gray space.
- (instancetype)init NS_DESIGNATED_INITIALIZER;
/// Reads a color from a keyed archive: the layouts of NSColorSpace 1 through 6 (RGB, white, CMYK, catalog) and a color with a space of its own. A color from any other archive is nil.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;

/// Creates a color with components in a specified color space.
+ (NSColor *)colorWithColorSpace:(NSColorSpace *)space components:(const CGFloat *)components count:(NSInteger)numberOfComponents NS_SWIFT_NAME(color(colorSpace:components:count:));
/// Creates an RGB color from hue, saturation and brightness in the given space.
+ (NSColor *)colorWithColorSpace:(NSColorSpace *)space hue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(color(colorSpace:hue:saturation:brightness:alpha:)) API_AVAILABLE(macos(10.12));
/// Creates an AppKit color from a Core Graphics color.
+ (nullable NSColor *)colorWithCGColor:(CGColorRef)cgColor NS_SWIFT_NAME(color(cgColor:)) API_AVAILABLE(macos(10.8));
/// A color in sRGB. The components are kept as given, not clamped.
+ (NSColor *)colorWithSRGBRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(srgbRed:green:blue:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithSRGBRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(init(srgbRed:green:blue:alpha:));
/// A color in sRGB; the same as colorWithSRGBRed:green:blue:alpha:.
+ (NSColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(red:green:blue:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(init(red:green:blue:alpha:));
/// A color in the Display P3 space.
+ (NSColor *)colorWithDisplayP3Red:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(displayP3Red:green:blue:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithDisplayP3Red:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(init(displayP3Red:green:blue:alpha:));
/// A color in the calibrated (generic) RGB space.
+ (NSColor *)colorWithCalibratedRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(calibratedRed:green:blue:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithCalibratedRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(init(calibratedRed:green:blue:alpha:));
/// A color in the device RGB space.
+ (NSColor *)colorWithDeviceRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(deviceRed:green:blue:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithDeviceRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(init(deviceRed:green:blue:alpha:));
/// A color in the generic gray space with gamma 2.2.
+ (NSColor *)colorWithGenericGamma22White:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(color(genericGamma22White:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithGenericGamma22White:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(init(genericGamma22White:alpha:));
/// A gray in the same space as colorWithGenericGamma22White:alpha:.
+ (NSColor *)colorWithWhite:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(color(white:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithWhite:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(init(white:alpha:));
/// A color in the calibrated gray space.
+ (NSColor *)colorWithCalibratedWhite:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(color(calibratedWhite:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithCalibratedWhite:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(init(calibratedWhite:alpha:));
/// A color in the device gray space.
+ (NSColor *)colorWithDeviceWhite:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(color(deviceWhite:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithDeviceWhite:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(init(deviceWhite:alpha:));
/// A color in sRGB given by hue, saturation and brightness, each from 0 to 1.
+ (NSColor *)colorWithHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(color(hue:saturation:brightness:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(init(hue:saturation:brightness:alpha:));
/// A color in the calibrated RGB space given by hue, saturation and brightness.
+ (NSColor *)colorWithCalibratedHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(color(calibratedHue:saturation:brightness:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithCalibratedHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(init(calibratedHue:saturation:brightness:alpha:));
/// A color in the device RGB space given by hue, saturation and brightness.
+ (NSColor *)colorWithDeviceHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(color(deviceHue:saturation:brightness:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithDeviceHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(init(deviceHue:saturation:brightness:alpha:));
/// A color in the device CMYK space.
+ (NSColor *)colorWithDeviceCyan:(CGFloat)cyan magenta:(CGFloat)magenta yellow:(CGFloat)yellow black:(CGFloat)black alpha:(CGFloat)alpha NS_SWIFT_NAME(color(deviceCyan:magenta:yellow:black:alpha:));
/// The initializer for the factory above, which is how Swift makes the color.
- (instancetype)initWithDeviceCyan:(CGFloat)cyan magenta:(CGFloat)magenta yellow:(CGFloat)yellow black:(CGFloat)black alpha:(CGFloat)alpha NS_SWIFT_NAME(init(deviceCyan:magenta:yellow:black:alpha:));
/// The system color with the name, from the catalog "System"; nil for any other.
+ (nullable NSColor *)colorWithCatalogName:(NSString *)listName colorName:(NSString *)colorName NS_SWIFT_NAME(color(catalogName:colorName:));
/// The initializer for the factory above, which is how Swift makes the color.
- (nullable instancetype)initWithCatalogName:(NSString *)listName colorName:(NSString *)colorName NS_SWIFT_NAME(init(catalogName:colorName:));

+ (NSColor *)colorWithName:(nullable NSColorName)colorName dynamicProvider:(NSColor * (^)(NSAppearance *))dynamicProvider NS_SWIFT_NAME(color(name:dynamicProvider:)) API_AVAILABLE(macos(10.15));
+ (NSColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha exposure:(CGFloat)exposure NS_SWIFT_NAME(color(red:green:blue:alpha:exposure:)) API_AVAILABLE(macos(26.0));
+ (NSColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha linearExposure:(CGFloat)linearExposure NS_SWIFT_NAME(color(red:green:blue:alpha:linearExposure:)) API_AVAILABLE(macos(26.0));
- (NSColor *)colorByApplyingContentHeadroom:(CGFloat)contentHeadroom API_AVAILABLE(macos(26.0));
@property (readonly, copy) NSColor *standardDynamicRangeColor API_AVAILABLE(macos(26.0));
@property (readonly) CGFloat linearExposure API_AVAILABLE(macos(26.0));

// MARK: Standard colors

/// Black: 0 white.
@property (class, strong, readonly) NSColor *blackColor NS_SWIFT_NAME(black);
/// Dark gray: 1/3 white.
@property (class, strong, readonly) NSColor *darkGrayColor NS_SWIFT_NAME(darkGray);
/// Light gray: 2/3 white.
@property (class, strong, readonly) NSColor *lightGrayColor NS_SWIFT_NAME(lightGray);
/// White: 1 white.
@property (class, strong, readonly) NSColor *whiteColor NS_SWIFT_NAME(white);
/// Gray: 0.5 white.
@property (class, strong, readonly) NSColor *grayColor NS_SWIFT_NAME(gray);
/// Red: 1, 0, 0 in sRGB.
@property (class, strong, readonly) NSColor *redColor NS_SWIFT_NAME(red);
/// Green: 0, 1, 0 in sRGB.
@property (class, strong, readonly) NSColor *greenColor NS_SWIFT_NAME(green);
/// Blue: 0, 0, 1 in sRGB.
@property (class, strong, readonly) NSColor *blueColor NS_SWIFT_NAME(blue);
/// Cyan: 0, 1, 1 in sRGB.
@property (class, strong, readonly) NSColor *cyanColor NS_SWIFT_NAME(cyan);
/// Yellow: 1, 1, 0 in sRGB.
@property (class, strong, readonly) NSColor *yellowColor NS_SWIFT_NAME(yellow);
/// Magenta: 1, 0, 1 in sRGB.
@property (class, strong, readonly) NSColor *magentaColor NS_SWIFT_NAME(magenta);
/// Orange: 1, 0.5, 0 in sRGB.
@property (class, strong, readonly) NSColor *orangeColor NS_SWIFT_NAME(orange);
/// Purple: 0.5, 0, 0.5 in sRGB.
@property (class, strong, readonly) NSColor *purpleColor NS_SWIFT_NAME(purple);
/// Brown: 0.6, 0.4, 0.2 in sRGB.
@property (class, strong, readonly) NSColor *brownColor NS_SWIFT_NAME(brown);
/// Fully transparent: 0 white, 0 alpha.
@property (class, strong, readonly) NSColor *clearColor NS_SWIFT_NAME(clear);

// MARK: System colors, as the light appearance has them

/// The background of a window.
@property (class, strong, readonly) NSColor *windowBackgroundColor NS_SWIFT_NAME(windowBackgroundColor);
/// The background behind a page of content, as in a document viewer.
@property (class, strong, readonly) NSColor *underPageBackgroundColor NS_SWIFT_NAME(underPageBackgroundColor);
/// The background of content areas such as scroll views and tables.
@property (class, strong, readonly) NSColor *controlBackgroundColor NS_SWIFT_NAME(controlBackgroundColor);
/// The face of a control such as a button.
@property (class, strong, readonly) NSColor *controlColor NS_SWIFT_NAME(controlColor);
/// The text on a control.
@property (class, strong, readonly) NSColor *controlTextColor NS_SWIFT_NAME(controlTextColor);
/// The text on a disabled control.
@property (class, strong, readonly) NSColor *disabledControlTextColor NS_SWIFT_NAME(disabledControlTextColor);
/// The primary text of a label.
@property (class, strong, readonly) NSColor *labelColor NS_SWIFT_NAME(labelColor);
/// Text that is less important than a primary label.
@property (class, strong, readonly) NSColor *secondaryLabelColor NS_SWIFT_NAME(secondaryLabelColor);
/// Text that is less important than a secondary label.
@property (class, strong, readonly) NSColor *tertiaryLabelColor NS_SWIFT_NAME(tertiaryLabelColor);
/// Text that is the least important, such as a disabled label.
@property (class, strong, readonly) NSColor *quaternaryLabelColor NS_SWIFT_NAME(quaternaryLabelColor);
/// A label color fainter than the quaternary one.
@property (class, strong, readonly) NSColor *quinaryLabelColor NS_SWIFT_NAME(quinaryLabelColor);
/// The text of a document.
@property (class, strong, readonly) NSColor *textColor NS_SWIFT_NAME(textColor);
/// The background of document text.
@property (class, strong, readonly) NSColor *textBackgroundColor NS_SWIFT_NAME(textBackgroundColor);
/// The blinking insertion point in text.
@property (class, strong, readonly) NSColor *textInsertionPointColor NS_SWIFT_NAME(textInsertionPointColor);
/// The hint text shown in an empty field.
@property (class, strong, readonly) NSColor *placeholderTextColor NS_SWIFT_NAME(placeholderTextColor);
/// Selected document text.
@property (class, strong, readonly) NSColor *selectedTextColor NS_SWIFT_NAME(selectedTextColor);
/// The background of selected document text.
@property (class, strong, readonly) NSColor *selectedTextBackgroundColor NS_SWIFT_NAME(selectedTextBackgroundColor);
/// The face of a selected control.
@property (class, strong, readonly) NSColor *selectedControlColor NS_SWIFT_NAME(selectedControlColor);
/// The text on a selected control.
@property (class, strong, readonly) NSColor *selectedControlTextColor NS_SWIFT_NAME(selectedControlTextColor);
/// The background of selected content such as a table row.
@property (class, strong, readonly) NSColor *selectedContentBackgroundColor NS_SWIFT_NAME(selectedContentBackgroundColor);
/// The background of selected content in a window that is not key.
@property (class, strong, readonly) NSColor *unemphasizedSelectedContentBackgroundColor NS_SWIFT_NAME(unemphasizedSelectedContentBackgroundColor);
/// Selected text in a window that is not key.
@property (class, strong, readonly) NSColor *unemphasizedSelectedTextColor NS_SWIFT_NAME(unemphasizedSelectedTextColor);
/// The background of selected text in a window that is not key.
@property (class, strong, readonly) NSColor *unemphasizedSelectedTextBackgroundColor NS_SWIFT_NAME(unemphasizedSelectedTextBackgroundColor);
/// Text on emphasized selected content.
@property (class, strong, readonly) NSColor *alternateSelectedControlTextColor NS_SWIFT_NAME(alternateSelectedControlTextColor);
/// The text of the highlighted menu item.
@property (class, strong, readonly) NSColor *selectedMenuItemTextColor NS_SWIFT_NAME(selectedMenuItemTextColor);
/// The background of a table header cell.
@property (class, strong, readonly) NSColor *headerColor NS_SWIFT_NAME(headerColor);
/// The text of a table header cell.
@property (class, strong, readonly) NSColor *headerTextColor NS_SWIFT_NAME(headerTextColor);
/// The lines of a grid in a control.
@property (class, strong, readonly) NSColor *gridColor NS_SWIFT_NAME(gridColor);
/// A line that separates content.
@property (class, strong, readonly) NSColor *separatorColor NS_SWIFT_NAME(separatorColor);
/// The text of a link.
@property (class, strong, readonly) NSColor *linkColor NS_SWIFT_NAME(linkColor);
/// The color shadows tend toward.
@property (class, strong, readonly) NSColor *shadowColor NS_SWIFT_NAME(shadowColor);
/// The color highlights tend toward.
@property (class, strong, readonly) NSColor *highlightColor NS_SWIFT_NAME(highlightColor);
/// The ring around the control that has keyboard focus.
@property (class, strong, readonly) NSColor *keyboardFocusIndicatorColor NS_SWIFT_NAME(keyboardFocusIndicatorColor);
/// The frame of a window.
@property (class, strong, readonly) NSColor *windowFrameColor NS_SWIFT_NAME(windowFrameColor);
/// Text on the frame of a window.
@property (class, strong, readonly) NSColor *windowFrameTextColor NS_SWIFT_NAME(windowFrameTextColor);
/// The track of a scroll bar.
@property (class, strong, readonly) NSColor *scrollBarColor NS_SWIFT_NAME(scrollBarColor);
/// The knob of a scroll bar or slider.
@property (class, strong, readonly) NSColor *knobColor NS_SWIFT_NAME(knobColor);
/// The knob of a scroll bar or slider while it is selected.
@property (class, strong, readonly) NSColor *selectedKnobColor NS_SWIFT_NAME(selectedKnobColor);
/// The shadow of a control.
@property (class, strong, readonly) NSColor *controlShadowColor NS_SWIFT_NAME(controlShadowColor);
/// The darkest shadow of a control.
@property (class, strong, readonly) NSColor *controlDarkShadowColor NS_SWIFT_NAME(controlDarkShadowColor);
/// The highlight of a control.
@property (class, strong, readonly) NSColor *controlHighlightColor NS_SWIFT_NAME(controlHighlightColor);
/// The lightest highlight of a control.
@property (class, strong, readonly) NSColor *controlLightHighlightColor NS_SWIFT_NAME(controlLightHighlightColor);
/// The highlight of a find result.
@property (class, strong, readonly) NSColor *findHighlightColor NS_SWIFT_NAME(findHighlightColor);
/// The accent color the user picked for controls.
@property (class, strong, readonly) NSColor *controlAccentColor NS_SWIFT_NAME(controlAccentColor);
/// The system blue.
@property (class, strong, readonly) NSColor *systemBlueColor NS_SWIFT_NAME(systemBlue);
/// The system brown.
@property (class, strong, readonly) NSColor *systemBrownColor NS_SWIFT_NAME(systemBrown);
/// The system gray.
@property (class, strong, readonly) NSColor *systemGrayColor NS_SWIFT_NAME(systemGray);
/// The system green.
@property (class, strong, readonly) NSColor *systemGreenColor NS_SWIFT_NAME(systemGreen);
/// The system indigo.
@property (class, strong, readonly) NSColor *systemIndigoColor NS_SWIFT_NAME(systemIndigo);
/// The system orange.
@property (class, strong, readonly) NSColor *systemOrangeColor NS_SWIFT_NAME(systemOrange);
/// The system pink.
@property (class, strong, readonly) NSColor *systemPinkColor NS_SWIFT_NAME(systemPink);
/// The system purple.
@property (class, strong, readonly) NSColor *systemPurpleColor NS_SWIFT_NAME(systemPurple);
/// The system red.
@property (class, strong, readonly) NSColor *systemRedColor NS_SWIFT_NAME(systemRed);
/// The system teal.
@property (class, strong, readonly) NSColor *systemTealColor NS_SWIFT_NAME(systemTeal);
/// The system yellow.
@property (class, strong, readonly) NSColor *systemYellowColor NS_SWIFT_NAME(systemYellow);
/// The system mint.
@property (class, strong, readonly) NSColor *systemMintColor NS_SWIFT_NAME(systemMint);
/// The system cyan.
@property (class, strong, readonly) NSColor *systemCyanColor NS_SWIFT_NAME(systemCyan);
/// The fill of a thin shape such as a slider track.
@property (class, strong, readonly) NSColor *systemFillColor NS_SWIFT_NAME(systemFill);
/// The fill of a medium-sized shape such as a switch.
@property (class, strong, readonly) NSColor *secondarySystemFillColor NS_SWIFT_NAME(secondarySystemFill);
/// The fill of a large shape such as an input field.
@property (class, strong, readonly) NSColor *tertiarySystemFillColor NS_SWIFT_NAME(tertiarySystemFill);
/// The fill of a large area such as an expanded cell.
@property (class, strong, readonly) NSColor *quaternarySystemFillColor NS_SWIFT_NAME(quaternarySystemFill);
/// The faintest fill, for the largest areas.
@property (class, strong, readonly) NSColor *quinarySystemFillColor NS_SWIFT_NAME(quinarySystemFill);
/// The face of a selected control in a window that is not key.
@property (class, strong, readonly) NSColor *secondarySelectedControlColor NS_SWIFT_NAME(secondarySelectedControlColor);
/// The face of emphasized selected content.
@property (class, strong, readonly) NSColor *alternateSelectedControlColor NS_SWIFT_NAME(alternateSelectedControlColor);
/// The highlight behind the selected menu item.
@property (class, strong, readonly) NSColor *selectedMenuItemColor NS_SWIFT_NAME(selectedMenuItemColor);
/// The two colors for alternating rows of a list: the background of content areas, and a slightly darker one.
@property (class, strong, readonly) NSArray<NSColor *> *alternatingContentBackgroundColors;
/// The same two colors, by their older name.
@property (class, strong, readonly) NSArray<NSColor *> *controlAlternatingRowBackgroundColors;

@property (class, readonly) NSControlTint currentControlTint;
+ (NSColor *)colorForControlTint:(NSControlTint)controlTint NS_SWIFT_NAME(color(for:));
@property (class) BOOL ignoresAlpha;
- (nullable NSColor *)highlightWithLevel:(CGFloat)level;
- (nullable NSColor *)shadowWithLevel:(CGFloat)level;
- (NSColor *)colorWithSystemEffect:(NSColorSystemEffect)systemEffect API_AVAILABLE(macos(10.14));
- (nullable NSColor *)blendedColorWithFraction:(CGFloat)fraction ofColor:(NSColor *)color;

// MARK: Reading a color

/// Whether the color is component based, a pattern, or a catalog color.
@property (readonly) NSColorType type;
/// The color with its components, for a catalog color: its value in the current appearance. A color that already has components is returned as it is; a pattern color has none, so the answer is nil.
- (nullable NSColor *)colorUsingType:(NSColorType)type NS_SWIFT_NAME(usingType(_:));
/// The component color space.
@property (readonly, strong) NSColorSpace *colorSpace;
/// Converts the color to a different color space.
- (nullable NSColor *)colorUsingColorSpace:(NSColorSpace *)space;
- (nullable NSColor *)colorUsingColorSpaceName:(nullable NSColorSpaceName)name device:(nullable NSDictionary *)deviceDescription NS_SWIFT_NAME(usingColorSpaceName(_:device:));
- (nullable NSColor *)colorUsingColorSpaceName:(NSColorSpaceName)name NS_SWIFT_NAME(usingColorSpaceName(_:));
/// Returns the corresponding Core Graphics color.
@property (readonly) CGColorRef CGColor NS_RETURNS_INNER_POINTER API_AVAILABLE(macos(10.8));
/// The name of the color space: for catalog colors "NSNamedColorSpace", for the calibrated and device spaces their historic names, and "NSCustomColorSpace" for the rest.
@property (readonly, copy) NSColorSpaceName colorSpaceName;
/// For a catalog color, the catalog it is in; nil for the others.
@property (nullable, readonly, copy) NSString *catalogNameComponent;
/// For a catalog color, its name in the catalog; nil for the others.
@property (nullable, readonly, copy) NSString *colorNameComponent;
@property (nullable, readonly, copy) NSString *localizedCatalogNameComponent;
@property (nullable, readonly, copy) NSString *localizedColorNameComponent;
/// How many numbers describe the color, alpha included: 4 for RGB, 2 for gray, 5 for CMYK, and 0 for a catalog color.
@property (readonly) NSInteger numberOfComponents;
/// Writes the components, alpha last, to the array, which has room for numberOfComponents of them.
- (void)getComponents:(CGFloat *)components;
/// The alpha of the color; for a catalog color, the alpha in the current drawing appearance.
@property (readonly) CGFloat alphaComponent;
/// The red component of an RGB color; 0 for another kind.
@property (readonly) CGFloat redComponent;
/// The green component of an RGB color; 0 for another kind.
@property (readonly) CGFloat greenComponent;
/// The blue component of an RGB color; 0 for another kind.
@property (readonly) CGFloat blueComponent;
/// Reads the components of an RGB color, any of them left alone if the pointer is null.
- (void)getRed:(nullable CGFloat *)red green:(nullable CGFloat *)green blue:(nullable CGFloat *)blue alpha:(nullable CGFloat *)alpha;
/// The hue of an RGB color, from 0 to 1: a pure red has hue 1, not 0; 0 for another kind.
@property (readonly) CGFloat hueComponent;
/// The saturation of an RGB color; 0 for another kind.
@property (readonly) CGFloat saturationComponent;
/// The brightness of an RGB color; 0 for another kind.
@property (readonly) CGFloat brightnessComponent;
/// Reads the hue, saturation and brightness of an RGB color.
- (void)getHue:(nullable CGFloat *)hue saturation:(nullable CGFloat *)saturation brightness:(nullable CGFloat *)brightness alpha:(nullable CGFloat *)alpha;
/// The gray level of a gray color; 0 for another kind.
@property (readonly) CGFloat whiteComponent;
/// Reads the gray level of a gray color.
- (void)getWhite:(nullable CGFloat *)white alpha:(nullable CGFloat *)alpha;
/// The cyan component of a CMYK color; 0 for another kind.
@property (readonly) CGFloat cyanComponent;
/// The magenta component of a CMYK color; 0 for another kind.
@property (readonly) CGFloat magentaComponent;
/// The yellow component of a CMYK color; 0 for another kind.
@property (readonly) CGFloat yellowComponent;
/// The black component of a CMYK color; 0 for another kind.
@property (readonly) CGFloat blackComponent;
/// Reads the components of a CMYK color.
- (void)getCyan:(nullable CGFloat *)cyan magenta:(nullable CGFloat *)magenta yellow:(nullable CGFloat *)yellow black:(nullable CGFloat *)black alpha:(nullable CGFloat *)alpha;
/// The same color with another alpha. A catalog color gives a component-based sRGB color.
- (NSColor *)colorWithAlphaComponent:(CGFloat)alpha;

// MARK: Setting a color

/// Makes this the fill and stroke color of the current graphics context and its CoreGraphics context; nothing happens if there is none.
- (void)set;
/// Makes this the fill color of the current graphics context.
- (void)setFill;
/// Makes this the stroke color of the current graphics context.
- (void)setStroke;
/// Fills the rectangle with this color, source over, as a swatch; nothing happens if there is no current context.
- (void)drawSwatchInRect:(NSRect)rect NS_SWIFT_NAME(drawSwatch(in:));

/// The image a pattern color tiles; a copy of the image it was made with.
@property (readonly, copy) NSImage *patternImage;

@end

@class CIColor;

/// Colors from asset catalogs, images and Core Image.
@interface NSColor (NSColorSources)
/// The color of the name in the bundle's asset catalog (the main bundle's when nil), or nil.
+ (nullable NSColor *)colorNamed:(NSColorName)name bundle:(nullable NSBundle *)bundle;
/// The color of the name in the main bundle's asset catalog, or nil.
+ (nullable NSColor *)colorNamed:(NSColorName)name;
/// A color that fills by tiling the image.
+ (NSColor *)colorWithPatternImage:(NSImage *)image;
/// The Core Image color's components in its color space.
+ (NSColor *)colorWithCIColor:(CIColor *)color;
@end

@class NSPasteboard;
/// Colors on pasteboards, and the scrubber's background.
@interface NSColor (NSColorServices)
/// The pattern behind a textured scrubber: a strip of four gray columns.
@property (class, strong, readonly) NSColor *scrubberTexturedBackgroundColor API_UNAVAILABLE(macCatalyst);
/// The color on the pasteboard, nil when there is none.
+ (nullable NSColor *)colorFromPasteboard:(NSPasteboard *)pasteBoard API_UNAVAILABLE(macCatalyst);
/// Writes the color under the color types, when the pasteboard has declared one of them.
- (void)writeToPasteboard:(NSPasteboard *)pasteBoard API_UNAVAILABLE(macCatalyst);
/// A color is read from the color type.
+ (NSArray<NSPasteboardType> *)readableTypesForPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
/// A color is written as the color type.
- (NSArray<NSPasteboardType> *)writableTypesForPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
/// The color archived for the color type; nil for any other.
- (nullable id)pasteboardPropertyListForType:(NSPasteboardType)type API_UNAVAILABLE(macCatalyst);
@end

/// A name for the color that assistive apps read out.
@interface NSColor (NSColorNaming)
/// A short description of the color: its lightness, and its hue or gray level, such as "dark red" or "very light gray".
@property (readonly, copy) NSString *accessibilityName API_UNAVAILABLE(macCatalyst);
@end

// On Mac Catalyst the initializer of this name takes UIKit's color, from UIKit's headers: this one is for macOS only.
#if !TARGET_OS_IPHONE
/// Core Image colors of AppKit colors.
@interface CIColor (NSAppKitAdditions)
/// A Core Image color of the color's components in its color space; nil for a color with no components, such as a pattern.
- (nullable instancetype)initWithColor:(NSColor *)color;
@end
#endif

/// Reading colors from NeXT-era archives.
@interface NSCoder (NSAppKitColorExtensions)
/// Reads a color archived by a NeXT program: a model byte, then 16-bit components, made into a device CMYK color; nil for an archive of no color.
- (null_unspecified NSColor *)decodeNXColor API_DEPRECATED("", macos(10.0, 10.9)) API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
