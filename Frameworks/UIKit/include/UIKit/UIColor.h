#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// An immutable color in the sRGB space, or a shade of gray, with an opacity.
NS_SWIFT_UI_ACTOR
@interface UIColor : NSObject <NSCopying>

/// A color from red, green, blue and opacity, each from 0 to 1.
- (instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_DESIGNATED_INITIALIZER;
/// A gray from 0 (black) to 1 (white), with an opacity.
- (instancetype)initWithWhite:(CGFloat)white alpha:(CGFloat)alpha;
/// A color from hue, saturation, brightness and opacity, each from 0 to 1.
- (instancetype)initWithHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha;
/// A color with the components of a Core Graphics color.
- (instancetype)initWithCGColor:(CGColorRef)cgColor;

/// The same as `initWithRed:green:blue:alpha:`.
+ (UIColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(red:green:blue:alpha:));
/// The same as `initWithWhite:alpha:`.
+ (UIColor *)colorWithWhite:(CGFloat)white alpha:(CGFloat)alpha NS_SWIFT_NAME(color(white:alpha:));
/// The same as `initWithHue:saturation:brightness:alpha:`.
+ (UIColor *)colorWithHue:(CGFloat)hue saturation:(CGFloat)saturation brightness:(CGFloat)brightness alpha:(CGFloat)alpha NS_SWIFT_NAME(color(hue:saturation:brightness:alpha:));
/// The same as `initWithCGColor:`.
+ (UIColor *)colorWithCGColor:(CGColorRef)cgColor NS_SWIFT_NAME(color(cgColor:));
/// A color of the Display P3 values, taken as the same numbers in sRGB.
+ (UIColor *)colorWithDisplayP3Red:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(displayP3Red:green:blue:alpha:));

/// The basic colors. Black: a gray of 0.
@property (class, nonatomic, readonly) UIColor *blackColor NS_SWIFT_NAME(black);
/// A gray of one third.
@property (class, nonatomic, readonly) UIColor *darkGrayColor NS_SWIFT_NAME(darkGray);
/// A gray of two thirds.
@property (class, nonatomic, readonly) UIColor *lightGrayColor NS_SWIFT_NAME(lightGray);
/// A gray of 1.
@property (class, nonatomic, readonly) UIColor *whiteColor NS_SWIFT_NAME(white);
/// A gray of one half.
@property (class, nonatomic, readonly) UIColor *grayColor NS_SWIFT_NAME(gray);
/// Full red.
@property (class, nonatomic, readonly) UIColor *redColor NS_SWIFT_NAME(red);
/// Full green.
@property (class, nonatomic, readonly) UIColor *greenColor NS_SWIFT_NAME(green);
/// Full blue.
@property (class, nonatomic, readonly) UIColor *blueColor NS_SWIFT_NAME(blue);
/// Full green and blue.
@property (class, nonatomic, readonly) UIColor *cyanColor NS_SWIFT_NAME(cyan);
/// Full red and green.
@property (class, nonatomic, readonly) UIColor *yellowColor NS_SWIFT_NAME(yellow);
/// Full red and blue.
@property (class, nonatomic, readonly) UIColor *magentaColor NS_SWIFT_NAME(magenta);
/// Full red with half green.
@property (class, nonatomic, readonly) UIColor *orangeColor NS_SWIFT_NAME(orange);
/// Half red with half blue.
@property (class, nonatomic, readonly) UIColor *purpleColor NS_SWIFT_NAME(purple);
/// Red 0.6, green 0.4, blue 0.2.
@property (class, nonatomic, readonly) UIColor *brownColor NS_SWIFT_NAME(brown);
/// Fully transparent.
@property (class, nonatomic, readonly) UIColor *clearColor NS_SWIFT_NAME(clear);

/// The system accent colors, in their light-appearance values; there is
/// no dark appearance yet. System red.
@property (class, nonatomic, readonly) UIColor *systemRedColor NS_SWIFT_NAME(systemRed);
/// System orange, in its light value.
@property (class, nonatomic, readonly) UIColor *systemOrangeColor NS_SWIFT_NAME(systemOrange);
/// System yellow, in its light value.
@property (class, nonatomic, readonly) UIColor *systemYellowColor NS_SWIFT_NAME(systemYellow);
/// System green, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGreenColor NS_SWIFT_NAME(systemGreen);
/// System teal, in its light value.
@property (class, nonatomic, readonly) UIColor *systemTealColor NS_SWIFT_NAME(systemTeal);
/// System blue, in its light value.
@property (class, nonatomic, readonly) UIColor *systemBlueColor NS_SWIFT_NAME(systemBlue);
/// System indigo, in its light value.
@property (class, nonatomic, readonly) UIColor *systemIndigoColor NS_SWIFT_NAME(systemIndigo);
/// System purple, in its light value.
@property (class, nonatomic, readonly) UIColor *systemPurpleColor NS_SWIFT_NAME(systemPurple);
/// System pink, in its light value.
@property (class, nonatomic, readonly) UIColor *systemPinkColor NS_SWIFT_NAME(systemPink);
/// The system grays, in their light-appearance values, from darkest to
/// lightest. The first, system gray.
@property (class, nonatomic, readonly) UIColor *systemGrayColor NS_SWIFT_NAME(systemGray);
/// The second system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray2Color NS_SWIFT_NAME(systemGray2);
/// The third system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray3Color NS_SWIFT_NAME(systemGray3);
/// The fourth system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray4Color NS_SWIFT_NAME(systemGray4);
/// The fifth system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray5Color NS_SWIFT_NAME(systemGray5);
/// The sixth and lightest system gray, in its light value.
@property (class, nonatomic, readonly) UIColor *systemGray6Color NS_SWIFT_NAME(systemGray6);

/// Reads the red, green, blue and opacity; false if the color has no such form.
- (BOOL)getRed:(nullable CGFloat *)red green:(nullable CGFloat *)green blue:(nullable CGFloat *)blue alpha:(nullable CGFloat *)alpha;
/// Reads the gray level and opacity; true only for a color made as a gray.
- (BOOL)getWhite:(nullable CGFloat *)white alpha:(nullable CGFloat *)alpha;
/// Reads the hue, saturation, brightness and opacity.
- (BOOL)getHue:(nullable CGFloat *)hue saturation:(nullable CGFloat *)saturation brightness:(nullable CGFloat *)brightness alpha:(nullable CGFloat *)alpha;

/// The same color with another opacity.
- (UIColor *)colorWithAlphaComponent:(CGFloat)alpha;

/// A Core Graphics color of the same components, owned by this color.
@property (nonatomic, readonly) CGColorRef CGColor CF_RETURNS_NOT_RETAINED;

/// Makes this color the fill color of the current context.
- (void)setFill;
/// Makes this color the stroke color of the current context.
- (void)setStroke;
/// Makes this color both the fill and the stroke color of the current context.
- (void)set;

@end

NS_ASSUME_NONNULL_END
