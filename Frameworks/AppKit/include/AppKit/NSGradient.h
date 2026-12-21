#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSColor.h>
#import <AppKit/NSColorSpace.h>

@class NSBezierPath;

NS_ASSUME_NONNULL_BEGIN

/// Whether a gradient drawn between two points also covers the plane beyond them.
typedef NS_OPTIONS(NSUInteger, NSGradientDrawingOptions) {
    /// The first color fills the plane before the starting location.
    NSGradientDrawsBeforeStartingLocation = (1 << 0),
    /// The last color fills the plane after the ending location.
    NSGradientDrawsAfterEndingLocation = (1 << 1),
} NS_SWIFT_NAME(NSGradient.DrawingOptions);

/// A blend between colors placed at locations from 0 to 1, drawn along a
/// line, at an angle across a rectangle or out of a center. Every color is
/// held in the gradient's color space, and the stops are kept in order of
/// location.
@interface NSGradient : NSObject <NSCopying, NSSecureCoding>

/// Makes a gradient from one color to another, in the sRGB color space, or nil if a color cannot be converted to it.
- (nullable instancetype)initWithStartingColor:(NSColor *)startingColor endingColor:(NSColor *)endingColor API_UNAVAILABLE(macCatalyst);
/// Makes a gradient with the colors spread evenly from 0 to 1 in the sRGB color space. A single color is used at both ends.
- (nullable instancetype)initWithColors:(NSArray<NSColor *> *)colorArray API_UNAVAILABLE(macCatalyst);
/// Makes a gradient from a list of colors, each followed by its location, as a nil-terminated list: a color, a location, another color and so on.
- (nullable instancetype)initWithColorsAndLocations:(NSColor *)firstColor, ... NS_REQUIRES_NIL_TERMINATION API_UNAVAILABLE(macCatalyst);
/// Makes a gradient with the colors at the locations (evenly spread when the locations are NULL), converted to the color space.
- (nullable instancetype)initWithColors:(NSArray<NSColor *> *)colorArray atLocations:(nullable const CGFloat *)locations colorSpace:(NSColorSpace *)colorSpace NS_DESIGNATED_INITIALIZER API_UNAVAILABLE(macCatalyst);
/// Reads a gradient from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;

/// Fills the plane with the gradient along the line between the points; the options say whether it continues past either end.
- (void)drawFromPoint:(NSPoint)startingPoint toPoint:(NSPoint)endingPoint options:(NSGradientDrawingOptions)options;
/// Fills the rectangle with the gradient along an axis at the angle in degrees, anticlockwise from the x axis (clockwise in a flipped context).
- (void)drawInRect:(NSRect)rect angle:(CGFloat)angle;
/// Fills the path with the gradient at the angle, as drawInRect:angle: does for the path's bounds.
- (void)drawInBezierPath:(NSBezierPath *)path angle:(CGFloat)angle;
/// Fills the plane with a gradient between two circles, the first color at the starting one.
- (void)drawFromCenter:(NSPoint)startCenter radius:(CGFloat)startRadius toCenter:(NSPoint)endCenter radius:(CGFloat)endRadius options:(NSGradientDrawingOptions)options;
/// Fills the rectangle with a gradient that spreads from a point out to the farthest corner; the position is relative, -1 to 1 across the rectangle with 0 the middle.
- (void)drawInRect:(NSRect)rect relativeCenterPosition:(NSPoint)relativeCenterPosition;
/// Fills the path with a radial gradient, as drawInRect:relativeCenterPosition: does for the path's bounds.
- (void)drawInBezierPath:(NSBezierPath *)path relativeCenterPosition:(NSPoint)relativeCenterPosition;

/// The color space the stops are held in.
@property (readonly, strong) NSColorSpace *colorSpace;
/// How many color stops there are.
@property (readonly) NSInteger numberOfColorStops;
/// Gives the color and location of the stop at the index; either out-parameter may be NULL.
- (void)getColor:(NSColor * _Nonnull __autoreleasing * _Nullable)color location:(nullable CGFloat *)location atIndex:(NSInteger)index API_UNAVAILABLE(macCatalyst);
/// The color the gradient has at a location: the first stop's before it, the last one's after it, and a blend of the neighbors between.
- (NSColor *)interpolatedColorAtLocation:(CGFloat)location API_UNAVAILABLE(macCatalyst);

@end

NS_ASSUME_NONNULL_END
