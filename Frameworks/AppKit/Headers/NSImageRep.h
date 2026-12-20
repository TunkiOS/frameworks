#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSColor.h>
#import <AppKit/NSGraphicsContext.h>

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


// MARK: Drawing

/// Draws the picture at its own size with its lower left corner at the origin of the current context. A plain representation has nothing to draw and answers no.
- (BOOL)draw;
/// Draws the picture to fit the rectangle in the current context.
- (BOOL)drawInRect:(NSRect)rect;
/// Draws the part of the picture, in its own point coordinates (the zero rectangle for all of it), into the rectangle, in the compositing operation and opacity. The picture is turned over if the context is flipped and the flag says to respect that. Answers whether it drew.
- (BOOL)drawInRect:(NSRect)dstSpacePortionRect fromRect:(NSRect)srcSpacePortionRect operation:(NSCompositingOperation)op fraction:(CGFloat)requestedAlpha respectFlipped:(BOOL)respectContextIsFlipped hints:(nullable NSDictionary<NSString *, id> *)hints;
/// Draws the picture at its own size with its lower left corner at the point.
- (BOOL)drawAtPoint:(NSPoint)point;
/// The picture as a CoreGraphics image, or nil if the representation has no pixels it can give. The proposed rectangle and context are not used to choose among resolutions.
- (nullable CGImageRef)CGImageForProposedRect:(nullable NSRect *)proposedDestRect context:(nullable NSGraphicsContext *)referenceContext hints:(nullable NSDictionary<NSString *, id> *)hints NS_RETURNS_INNER_POINTER NS_SWIFT_NAME(cgImage(forProposedRect:context:hints:));

@end

NS_ASSUME_NONNULL_END
