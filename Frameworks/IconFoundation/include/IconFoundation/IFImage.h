// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A picture of an icon at one size.
__attribute__((visibility("default")))
@interface IFImage : NSObject

/// A picture with a number of pixels to a point.
- (instancetype)initWithCGImage:(nullable CGImageRef)image scale:(double)scale;
/// A picture that says from which size on it is meant, and whether it only stands for another.
- (instancetype)initWithCGImage:(nullable CGImageRef)image scale:(double)scale minimumSize:(CGSize)size placeholder:(BOOL)isPlaceholder;
/// The first picture of a file, one pixel to a point.
- (instancetype)initWithContentsOfURL:(NSURL *)url;
/// The first picture of a file.
- (instancetype)initWithContentsOfURL:(NSURL *)url scale:(double)scale;

/// The picture, if there is one.
@property (readonly, nullable) CGImageRef CGImage CF_RETURNS_NOT_RETAINED;
/// How many pixels there are to a point.
@property (readonly) double scale;
/// The size in pixels.
@property (readonly) CGSize pixelSize;
/// The size in points.
@property (readonly) CGSize size;
/// The size that the icon is said to have, which is that of the picture unless it is set.
@property CGSize iconSize;
/// The size from which on the picture is meant.
@property CGSize minimumSize;
/// The longer side in points.
@property (readonly) double dimension;
/// Whether the picture only stands for another.
@property BOOL placeholder;
/// Whether there is no larger picture of the icon.
@property BOOL largest;

@end

NS_ASSUME_NONNULL_END
