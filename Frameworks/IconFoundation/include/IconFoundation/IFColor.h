// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A color of an icon.
__attribute__((visibility("default")))
@interface IFColor : NSObject <NSCopying>

/// White that covers everything.
@property (class, readonly) IFColor *white;
/// Black that covers everything.
@property (class, readonly) IFColor *black;

/// A color of red, green and blue parts from 0 to 1, for whatever display there is.
- (instancetype)initWithRed:(double)red green:(double)green blue:(double)blue alpha:(double)alpha;
/// A gray from 0, black, to 1.
- (instancetype)initWithWhite:(double)white alpha:(double)alpha;
/// A color of Core Graphics.
- (instancetype)initWithCGColor:(CGColorRef)color;

/// The color for Core Graphics.
@property (readonly, nullable) CGColorRef cgColor CF_RETURNS_NOT_RETAINED;
/// This color with a part of another one, from 0 for none of it to 1.
- (IFColor *)blendColorWithFraction:(double)fraction ofColor:(IFColor *)color NS_SWIFT_NAME(blend(withFraction:of:));

@end

NS_ASSUME_NONNULL_END
