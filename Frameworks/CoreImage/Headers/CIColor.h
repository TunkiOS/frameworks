#import <CoreImage/CoreImageDefines.h>
#import <Foundation/Foundation.h>
#import <CoreImage/CIVector.h>

NS_ASSUME_NONNULL_BEGIN

/// An immutable color: red, green, blue and alpha, as numbers that are not
/// premultiplied, in a color space (sRGB unless one is given). Filters take
/// colors of this class for their color inputs.
NS_SWIFT_SENDABLE
@interface CIColor : NSObject <NSSecureCoding, NSCopying>

/// Makes a color from a `CGColor`: gray and alpha, or red, green, blue and alpha.
+ (instancetype)colorWithCGColor:(CGColorRef)color NS_SWIFT_NAME(color(cgColor:));
/// Makes a color from its components, in sRGB.
+ (instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha NS_SWIFT_NAME(color(red:green:blue:alpha:));
/// Makes an opaque color from its components, in sRGB.
+ (instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue NS_SWIFT_NAME(color(red:green:blue:));
/// Makes a color from its components in the given color space; nil if the space is not an RGB one.
+ (nullable instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha
                           colorSpace:(CGColorSpaceRef)colorSpace NS_SWIFT_NAME(color(red:green:blue:alpha:colorSpace:));
/// Makes an opaque color from its components in the given color space; nil if the space is not an RGB one.
+ (nullable instancetype)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue
                           colorSpace:(CGColorSpaceRef)colorSpace NS_SWIFT_NAME(color(red:green:blue:colorSpace:));
/// Makes a color from text such as "1 0.5 0.25 1". One number is a gray, two a gray and alpha, three a color, and
/// four a color and alpha; text with none gives opaque black.
+ (instancetype)colorWithString:(NSString *)representation NS_SWIFT_NAME(color(string:));

/// Makes a color from a `CGColor`: gray and alpha, or red, green, blue and alpha.
- (instancetype)initWithCGColor:(CGColorRef)color NS_DESIGNATED_INITIALIZER;
/// Makes a color from its components, in sRGB.
- (instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha;
/// Makes an opaque color from its components, in sRGB.
- (instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue;
/// Makes a color from its components in the given color space; nil if the space is not an RGB one.
- (nullable instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha
                          colorSpace:(CGColorSpaceRef)colorSpace;
/// Makes an opaque color from its components in the given color space; nil if the space is not an RGB one.
- (nullable instancetype)initWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue colorSpace:(CGColorSpaceRef)colorSpace;

/// The number of components: always four.
@property (readonly) size_t numberOfComponents;
/// The components: red, green, blue and alpha. The memory belongs to the color.
@property (readonly) const CGFloat *components NS_RETURNS_INNER_POINTER;
/// The alpha component.
@property (readonly) CGFloat alpha;
/// The color space of the components.
@property (readonly) CGColorSpaceRef colorSpace CF_RETURNS_NOT_RETAINED;
/// The red component.
@property (readonly) CGFloat red;
/// The green component.
@property (readonly) CGFloat green;
/// The blue component.
@property (readonly) CGFloat blue;
/// The components as text, such as "1 0.5 0.25 1"; whole numbers have no fraction.
@property (readonly) NSString *stringRepresentation;

/// Opaque black.
@property (class, strong, readonly) CIColor *blackColor NS_SWIFT_NAME(black);
/// Opaque white.
@property (class, strong, readonly) CIColor *whiteColor NS_SWIFT_NAME(white);
/// Opaque middle gray.
@property (class, strong, readonly) CIColor *grayColor NS_SWIFT_NAME(gray);
/// Opaque red.
@property (class, strong, readonly) CIColor *redColor NS_SWIFT_NAME(red);
/// Opaque green.
@property (class, strong, readonly) CIColor *greenColor NS_SWIFT_NAME(green);
/// Opaque blue.
@property (class, strong, readonly) CIColor *blueColor NS_SWIFT_NAME(blue);
/// Opaque cyan.
@property (class, strong, readonly) CIColor *cyanColor NS_SWIFT_NAME(cyan);
/// Opaque magenta.
@property (class, strong, readonly) CIColor *magentaColor NS_SWIFT_NAME(magenta);
/// Opaque yellow.
@property (class, strong, readonly) CIColor *yellowColor NS_SWIFT_NAME(yellow);
/// Transparent black.
@property (class, strong, readonly) CIColor *clearColor NS_SWIFT_NAME(clear);

@end

NS_ASSUME_NONNULL_END
