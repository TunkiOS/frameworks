#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSImageRep.h>
#import <AppKit/NSGraphicsContext.h>
#import <AppKit/NSPasteboard.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// The name an image is registered under.
typedef NSString * NSImageName NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSImage.Name);

/// A picture made of representations, with a size in points. This holds the
/// size, the list of representations, the template flag and the registry of
/// named images. It reads no files and draws nothing; the pixels live in
/// the representations, such as NSBitmapImageRep.
NS_SWIFT_UI_ACTOR
#if !TARGET_OS_IPHONE
@interface NSImage : NSObject <NSCopying, NSSecureCoding>
#else
@interface NSImage : NSObject
#endif

/// Makes an image with no size and no representations.
- (instancetype)init;
/// Makes an image of the size, with no representations.
- (instancetype)initWithSize:(NSSize)size NS_DESIGNATED_INITIALIZER;
/// An image read from an archive: its bytes, its representations or its name, and its size.
- (instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// Makes an image from a CoreGraphics image, shown at the size; the zero size means one point to a pixel.
- (instancetype)initWithCGImage:(CGImageRef)cgImage size:(NSSize)size NS_SWIFT_NAME(init(cgImage:size:));
/// Makes an image of the bitmaps in image file data, sized as the first; nil if the data is not an image.
- (nullable instancetype)initWithData:(NSData *)data;
/// Makes an image of the file at the path, or nil.
- (nullable instancetype)initWithContentsOfFile:(NSString *)fileName;
/// Makes an image of the file at the URL, or nil.
- (nullable instancetype)initWithContentsOfURL:(NSURL *)url;
/// The image as a TIFF file of its first bitmap, or nil if it has none.
@property (nullable, readonly, strong) NSData *TIFFRepresentation NS_SWIFT_NAME(tiffRepresentation);
/// The image registered under the name, or nil. There are no built-in images. (The system has Swift call this as an initializer, NSImage(named:); here it is a method.)
+ (nullable NSImage *)imageNamed:(NSImageName)name NS_SWIFT_NAME(imageNamed(_:));
/// Registers the image under the name, replacing its old name, and answers whether it did; another image holding the name makes it fail, and nil removes the name. The first call with a name gives the image that name.
- (BOOL)setName:(nullable NSImageName)string;
/// The name the image is registered under, or nil.
- (nullable NSImageName)name;

/// The size in points. A new image has none until one is set or a representation gives it one.
@property NSSize size;
/// Whether the image is a template: a shape that is drawn in whatever color fits.
@property (getter=isTemplate) BOOL template NS_SWIFT_NAME(isTemplate);
/// The rectangle of the image that is used to align it, in its own coordinates; the whole image unless set.
@property NSRect alignmentRect;
/// A description for people who cannot see the image, or nil.
@property (nullable, copy) NSString *accessibilityDescription;
/// The representations, in the order they were added.
@property (readonly, copy) NSArray<NSImageRep *> *representations;
/// Adds a representation. An image with no size takes the size of the first one. The same one may be added again.
- (void)addRepresentation:(NSImageRep *)imageRep;
/// Takes out one occurrence of the representation.
- (void)removeRepresentation:(NSImageRep *)imageRep;
/// Whether the image has something to show: representations, or a size.
@property (readonly, getter=isValid) BOOL valid NS_SWIFT_NAME(isValid);


// MARK: Drawing

/// Whether the image is drawn turned over in a flipped context; no by default.
@property (getter=isFlipped) BOOL flipped NS_SWIFT_NAME(isFlipped);
/// Draws the part of the image (the zero rectangle for all of it) into the rectangle, in the compositing operation and opacity. In a flipped context it comes out upside down.
- (void)drawInRect:(NSRect)rect fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta NS_SWIFT_NAME(draw(in:from:operation:fraction:));
/// Draws the part of the image at the point, at the image's size.
- (void)drawAtPoint:(NSPoint)point fromRect:(NSRect)fromRect operation:(NSCompositingOperation)op fraction:(CGFloat)delta NS_SWIFT_NAME(draw(at:from:operation:fraction:));
/// Like drawInRect:fromRect:operation:fraction:, and the image is turned right way up in a flipped context if the flag says to respect the context.
- (void)drawInRect:(NSRect)dstSpacePortionRect fromRect:(NSRect)srcSpacePortionRect operation:(NSCompositingOperation)op fraction:(CGFloat)requestedAlpha respectFlipped:(BOOL)respectContextIsFlipped hints:(nullable NSDictionary<NSString *, id> *)hints NS_SWIFT_NAME(draw(in:from:operation:fraction:respectFlipped:hints:));
/// The CoreGraphics image of the best representation, or nil if none has one. The image is kept by the receiver.
- (nullable CGImageRef)CGImageForProposedRect:(nullable NSRect *)proposedDestRect context:(nullable NSGraphicsContext *)referenceContext hints:(nullable NSDictionary<NSString *, id> *)hints NS_RETURNS_INNER_POINTER NS_SWIFT_NAME(cgImage(forProposedRect:context:hints:));
/// Starts drawing into the image: makes a bitmap the size of the image the current context, with the previous context saved. Drawing ends with unlockFocus.
- (void)lockFocus;
/// Starts drawing into the image with the orientation chosen.
- (void)lockFocusFlipped:(BOOL)flipped;
/// Ends drawing into the image: the bitmap becomes the image's only representation and the previous context is current again.
- (void)unlockFocus;

@end

@class NSImageSymbolConfiguration;

/// Further ways to make, describe and draw an image.
@interface NSImage (NSImageAdditions)
/// An image of a file, read when it is first drawn; an empty image when the file cannot be read.
- (nullable instancetype)initByReferencingFile:(NSString *)fileName;
/// The image as a TIFF file; the compression asked for is not applied.
- (nullable NSData *)TIFFRepresentationUsingCompression:(NSTIFFCompression)comp factor:(float)factor;
/// How the image caches its drawing; kept as set.
@property NSImageCacheMode cacheMode;
/// The representation drawn for the rectangle: the one with the most pixels.
- (nullable NSImageRep *)bestRepresentationForRect:(NSRect)rect context:(nullable NSGraphicsContext *)referenceContext hints:(nullable NSDictionary<NSImageHintKey, id> *)hints;
/// Draws the whole image into the rectangle.
- (void)drawInRect:(NSRect)rect;
/// The image itself: symbols are drawn as they come.
- (nullable NSImage *)imageWithSymbolConfiguration:(NSImageSymbolConfiguration *)configuration;
@end

/// Making images that draw themselves and symbol images.
@interface NSImage (NSImageFactories)
/// An image of the size whose drawing the handler does each time it is drawn.
+ (instancetype)imageWithSize:(NSSize)size flipped:(BOOL)drawingHandlerShouldBeCalledWithFlippedContext drawingHandler:(BOOL (^)(NSRect dstRect))drawingHandler;
/// The system symbol of the name, or nil.
+ (nullable instancetype)imageWithSystemSymbolName:(NSString *)name accessibilityDescription:(nullable NSString *)description;
/// The system symbol of the name for a value from 0 to 1, or nil.
+ (nullable instancetype)imageWithSystemSymbolName:(NSString *)name variableValue:(double)value accessibilityDescription:(nullable NSString *)description;
/// The symbol of the name in the main bundle's catalog for a value from 0 to 1, or nil.
+ (nullable instancetype)imageWithSymbolName:(NSString *)name variableValue:(double)value;
@end

/// The older parts of an image.
@interface NSImage (Deprecated)
/// The file extensions and file types of the images that can be read.
+ (NSArray<NSString *> *)imageUnfilteredFileTypes;
/// The file extensions and file types of the images that can be read.
+ (NSArray<NSString *> *)imageFileTypes;
/// The pasteboard types images can be read from.
+ (NSArray<NSPasteboardType> *)imagePasteboardTypes;
/// The representation with the most pixels.
- (null_unspecified NSImageRep *)bestRepresentationForDevice:(null_unspecified NSDictionary *)deviceDescription;
/// Kept as set; drawing always scales.
- (void)setScalesWhenResized:(BOOL)flag;
/// Whether scaling was asked for; no by default.
- (BOOL)scalesWhenResized;
/// Kept as set.
- (void)setDataRetained:(BOOL)flag;
/// Whether the file's data is kept; no by default.
- (BOOL)isDataRetained;
/// Kept as set.
- (void)setCachedSeparately:(BOOL)flag;
/// Whether each representation is cached apart; no by default.
- (BOOL)isCachedSeparately;
/// Kept as set.
- (void)setCacheDepthMatchesImageDepth:(BOOL)flag;
/// Whether the cache's depth follows the image's; no by default.
- (BOOL)cacheDepthMatchesImageDepth;
/// Draws the image at the point, upright, with the opacity.
- (void)dissolveToPoint:(NSPoint)point fraction:(CGFloat)fraction;
/// Draws part of the image at the point, upright, with the opacity.
- (void)dissolveToPoint:(NSPoint)point fromRect:(NSRect)rect fraction:(CGFloat)fraction;
/// Draws the image at the point, upright.
- (void)compositeToPoint:(NSPoint)point operation:(NSCompositingOperation)operation;
/// Draws part of the image at the point, upright.
- (void)compositeToPoint:(NSPoint)point fromRect:(NSRect)rect operation:(NSCompositingOperation)operation;
/// Draws the image at the point, upright, with the opacity.
- (void)compositeToPoint:(NSPoint)point operation:(NSCompositingOperation)operation fraction:(CGFloat)fraction;
/// Draws part of the image at the point, upright, with the opacity.
- (void)compositeToPoint:(NSPoint)point fromRect:(NSRect)rect operation:(NSCompositingOperation)operation fraction:(CGFloat)fraction;
@end

/// Images among a bundle's resources.
@interface NSBundle (NSBundleImageExtension)
/// The image file of the name among the bundle's resources, or nil.
- (nullable NSImage *)imageForResource:(NSImageName)name;
@end

NS_ASSUME_NONNULL_END
