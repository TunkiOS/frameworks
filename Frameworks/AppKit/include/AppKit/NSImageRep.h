#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSColor.h>
#import <AppKit/NSGraphicsContext.h>
#import <AppKit/AppKitPlaceholderTypes.h>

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
- (BOOL)drawInRect:(NSRect)dstSpacePortionRect fromRect:(NSRect)srcSpacePortionRect operation:(NSCompositingOperation)op fraction:(CGFloat)requestedAlpha respectFlipped:(BOOL)respectContextIsFlipped hints:(nullable NSDictionary<NSImageHintKey, id> *)hints;
/// Draws the picture at its own size with its lower left corner at the point.
- (BOOL)drawAtPoint:(NSPoint)point;
/// The picture as a CoreGraphics image, or nil if the representation has no pixels it can give. The proposed rectangle and context are not used to choose among resolutions.
- (nullable CGImageRef)CGImageForProposedRect:(nullable NSRect *)proposedDestRect context:(nullable NSGraphicsContext *)referenceContext hints:(nullable NSDictionary<NSImageHintKey, id> *)hints NS_RETURNS_INNER_POINTER NS_SWIFT_NAME(cgImage(forProposedRect:context:hints:));

@end

@class NSPasteboard;

/// Archiving and copying a representation, its layout direction, and the
/// registry of the representation classes that read image files.
@interface NSImageRep (NSImageRepServices)
/// Writes the size, the numbers that are set, the color space and the layout direction.
- (void)encodeWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
/// Another representation of the same class with the same numbers.
- (id)copyWithZone:(nullable NSZone *)zone API_UNAVAILABLE(macCatalyst);
/// Which way the picture reads, unspecified until set.
@property NSImageLayoutDirection layoutDirection API_UNAVAILABLE(macCatalyst);
/// Adds the class to the registry, unless it is there already, and posts that the registry changed.
+ (void)registerImageRepClass:(Class)imageRepClass API_UNAVAILABLE(macCatalyst);
/// Takes the class out of the registry and posts that the registry changed.
+ (void)unregisterImageRepClass:(Class)imageRepClass NS_SWIFT_NAME(unregisterClass(_:)) API_UNAVAILABLE(macCatalyst);
/// The classes that read image data, bitmaps first.
@property (class, readonly, copy) NSArray<Class> *registeredImageRepClasses NS_SWIFT_NAME(registeredClasses) API_UNAVAILABLE(macCatalyst);
/// The first registered class that reads files of the extension or quoted file type code, or nil.
+ (nullable Class)imageRepClassForFileType:(NSString *)type NS_SWIFT_NAME(class(forFileType:)) API_DEPRECATED("Use +imageRepClassForType: instead", macos(10.0, 10.10)) API_UNAVAILABLE(macCatalyst);
/// The first registered class that reads the older pasteboard type, or nil.
+ (nullable Class)imageRepClassForPasteboardType:(NSPasteboardType)type NS_SWIFT_NAME(class(forPasteboardType:)) API_DEPRECATED("Use +imageRepClassForType: instead", macos(10.0, 10.10)) API_UNAVAILABLE(macCatalyst);
/// The first registered class that reads the uniform type, or nil.
+ (nullable Class)imageRepClassForType:(NSString *)type NS_SWIFT_NAME(class(forType:)) API_UNAVAILABLE(macCatalyst);
/// The first registered class that can read the data, or nil.
+ (nullable Class)imageRepClassForData:(NSData *)data NS_SWIFT_NAME(class(for:)) API_UNAVAILABLE(macCatalyst);
/// Whether the class can read the data; a plain representation reads nothing.
+ (BOOL)canInitWithData:(NSData *)data API_UNAVAILABLE(macCatalyst);
/// The extensions and quoted file type codes the class reads.
+ (NSArray<NSString *> *)imageUnfilteredFileTypes API_DEPRECATED("Use +imageUnfilteredTypes instead", macos(10.0, 10.10)) API_UNAVAILABLE(macCatalyst);
/// The older pasteboard types the class reads.
+ (NSArray<NSPasteboardType> *)imageUnfilteredPasteboardTypes API_DEPRECATED("Use +imageUnfilteredTypes instead", macos(10.0, 10.10)) API_UNAVAILABLE(macCatalyst);
/// The file types the class reads, the same as the unfiltered ones in the other order.
+ (NSArray<NSString *> *)imageFileTypes API_DEPRECATED("Use +imageTypes instead", macos(10.0, 10.10)) API_UNAVAILABLE(macCatalyst);
/// A typed file name type for each file type, then the older pasteboard types.
+ (NSArray<NSPasteboardType> *)imagePasteboardTypes API_DEPRECATED("Use +imageTypes instead", macos(10.0, 10.10)) API_UNAVAILABLE(macCatalyst);
/// The uniform types the class reads.
@property (class, readonly, copy) NSArray<NSString *> *imageUnfilteredTypes API_UNAVAILABLE(macCatalyst);
/// The uniform types the class reads; there are no filter services to add more.
@property (class, readonly, copy) NSArray<NSString *> *imageTypes API_UNAVAILABLE(macCatalyst);
/// Whether the pasteboard holds data, or names a file, that the class reads.
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
/// The representations of the file, read by the class its type calls for; nil when none reads it.
+ (nullable NSArray<NSImageRep *> *)imageRepsWithContentsOfFile:(NSString *)filename API_UNAVAILABLE(macCatalyst);
/// The first representation of the file, or nil.
+ (nullable NSImageRep *)imageRepWithContentsOfFile:(NSString *)filename API_UNAVAILABLE(macCatalyst);
/// The representations of the file at the URL, or nil.
+ (nullable NSArray<NSImageRep *> *)imageRepsWithContentsOfURL:(NSURL *)url API_UNAVAILABLE(macCatalyst);
/// The first representation of the file at the URL, or nil.
+ (nullable NSImageRep *)imageRepWithContentsOfURL:(NSURL *)url API_UNAVAILABLE(macCatalyst);
/// The representations of the pasteboard's image data, or of the image file it names; nil when there is none.
+ (nullable NSArray<NSImageRep *> *)imageRepsWithPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
/// The first representation of the pasteboard's image, or nil.
+ (nullable NSImageRep *)imageRepWithPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
