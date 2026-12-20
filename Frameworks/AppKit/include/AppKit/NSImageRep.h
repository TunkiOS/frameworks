#import <Foundation/Foundation.h>
#import <AppKit/NSColor.h>

NS_ASSUME_NONNULL_BEGIN

/// One picture of an image, in some form. The base class holds the numbers
/// every representation has: its size in points, its size in pixels, the bits
/// of each sample, and whether it has an alpha channel. A subclass supplies
/// the pixels. A plain one has no size, no pixels and no alpha, and reports
/// itself as not opaque.
NS_SWIFT_UI_ACTOR
@interface NSImageRep : NSObject

/// Makes a representation of no size.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// The size the picture is meant to be shown at, in points.
@property NSSize size;
/// The width in pixels; 0 when it is not fixed.
@property NSInteger pixelsWide;
/// The height in pixels; 0 when it is not fixed.
@property NSInteger pixelsHigh;
/// The number of bits in each color sample; 0 when it is not fixed.
@property NSInteger bitsPerSample;
/// Whether the picture has an alpha channel.
@property (getter=hasAlpha) BOOL alpha NS_SWIFT_NAME(hasAlpha);
/// Whether every pixel is opaque. This is a flag to set, not worked out from the alpha channel.
@property (getter=isOpaque) BOOL opaque NS_SWIFT_NAME(isOpaque);
/// The name of the color space of the samples, "NSCalibratedRGBColorSpace" by default.
@property (copy) NSColorSpaceName colorSpaceName;

@end

NS_ASSUME_NONNULL_END
