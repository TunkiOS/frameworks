#import <AppKit/NSImageRep.h>

#import <CoreImage/CIImage.h>

@class NSBitmapImageRep;

NS_ASSUME_NONNULL_BEGIN

/// A Core Image image as an image representation, rendered when drawn.
@interface NSCIImageRep : NSImageRep
/// A representation of the image, sized to its extent.
- (instancetype)initWithCIImage:(CIImage *)image;
/// The image given.
@property (readonly, strong) CIImage *CIImage;
@end

/// Making a Core Image representation.
@interface NSCIImageRep (NSCIImageRepFactory)
/// A representation of the image.
+ (instancetype)imageRepWithCIImage:(CIImage *)image;
@end

/// Archiving and copying a Core Image representation.
@interface NSCIImageRep (NSImageRepServicesCoding)
/// Representations are archived as bitmaps of what they draw, so none is read back; nil.
- (nullable instancetype)initWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// A bitmap of what the representation draws, archived in its place.
- (nullable id)replacementObjectForKeyedArchiver:(NSKeyedArchiver *)archiver API_UNAVAILABLE(macCatalyst);
/// Another representation of the same image and size.
- (id)copyWithZone:(nullable NSZone *)zone API_UNAVAILABLE(macCatalyst);
@end

/// Core Image images of bitmaps, and drawing them into the current context.
@interface CIImage (NSAppKitAdditions)
/// An image of the bitmap's pixels, or nil when it has none.
- (nullable instancetype)initWithBitmapImageRep:(NSBitmapImageRep *)bitmapImageRep API_UNAVAILABLE(macCatalyst);
/// Renders the part of the image into the rectangle of the current context, with the operation and opacity; an empty part draws nothing.
- (void)drawInRect:(NSRect)rect fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta API_UNAVAILABLE(macCatalyst);
/// Renders the part of the image at its size with its lower left corner at the point.
- (void)drawAtPoint:(NSPoint)point fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
