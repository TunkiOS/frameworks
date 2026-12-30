#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/NSImageRep.h>
#import <AppKit/NSGraphicsContext.h>
#import <AppKit/NSPasteboard.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// The name an image is registered under.
typedef NSString * NSImageName NS_SWIFT_BRIDGED_TYPEDEF NS_SWIFT_NAME(NSImage.Name);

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
/// Makes an image of the representations of image file data (bitmaps, a PDF or a PICT picture), sized as the first; nil if no registered class reads it.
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
#ifdef __cplusplus
// The property's name is a keyword of C++.
- (BOOL)isTemplate;
- (void)setTemplate:(BOOL)isTemplate;
#else
@property (getter=isTemplate) BOOL template NS_SWIFT_NAME(isTemplate);
#endif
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
- (void)drawInRect:(NSRect)dstSpacePortionRect fromRect:(NSRect)srcSpacePortionRect operation:(NSCompositingOperation)op fraction:(CGFloat)requestedAlpha respectFlipped:(BOOL)respectContextIsFlipped hints:(nullable NSDictionary<NSImageHintKey, id> *)hints NS_SWIFT_NAME(draw(in:from:operation:fraction:respectFlipped:hints:));
/// The CoreGraphics image of the best representation, or nil if none has one. The image is kept by the receiver.
- (nullable CGImageRef)CGImageForProposedRect:(nullable NSRect *)proposedDestRect context:(nullable NSGraphicsContext *)referenceContext hints:(nullable NSDictionary<NSImageHintKey, id> *)hints NS_RETURNS_INNER_POINTER NS_SWIFT_NAME(cgImage(forProposedRect:context:hints:));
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
/// A copy of the image that keeps the configuration; symbols are drawn as they come.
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
/// The path of the image file of the name among the bundle's resources, or nil.
- (nullable NSString *)pathForImageResource:(NSImageName)name NS_SWIFT_NAME(pathForImageResource(_:)) API_UNAVAILABLE(macCatalyst);
/// The URL of the image file of the name among the bundle's resources, or nil.
- (nullable NSURL *)URLForImageResource:(NSImageName)name NS_SWIFT_NAME(urlForImageResource(_:)) API_UNAVAILABLE(macCatalyst);
@end

@protocol NSImageDelegate;
@class NSColor, NSLocale;

/// The rest of an image: how its representations are chosen and drawn,
/// how it stretches, and the types it is read and written as.
@interface NSImage (NSImageServices)
/// The color drawn behind the image's representations by drawRepresentation:inRect:; clear by default.
@property (copy) NSColor *backgroundColor API_UNAVAILABLE(macCatalyst);
/// Whether a PostScript representation is preferred when no resolution matches; no by default.
@property BOOL usesEPSOnResolutionMismatch API_UNAVAILABLE(macCatalyst);
/// Whether a representation's color matching weighs more than its resolution; yes by default.
@property BOOL prefersColorMatch API_UNAVAILABLE(macCatalyst);
/// Whether a representation of a multiple of the wanted resolution counts as matching; yes by default.
@property BOOL matchesOnMultipleResolution API_UNAVAILABLE(macCatalyst);
/// Whether a representation needs to fit only on its best axis; no by default.
@property BOOL matchesOnlyOnBestFittingAxis API_UNAVAILABLE(macCatalyst);
/// Fills the rectangle with the background color, then draws the representation into it.
- (BOOL)drawRepresentation:(NSImageRep *)imageRep inRect:(NSRect)rect API_UNAVAILABLE(macCatalyst);
/// Lets the image's cached drawing go; nothing is cached, so nothing changes.
- (void)recache API_UNAVAILABLE(macCatalyst);
/// Adds each representation in turn.
- (void)addRepresentations:(NSArray<NSImageRep *> *)imageReps API_UNAVAILABLE(macCatalyst);
/// The object told when the image cannot draw itself; kept weakly.
@property (nullable, weak) id<NSImageDelegate> delegate API_UNAVAILABLE(macCatalyst);
/// The uniform types of the registered representation classes.
@property (class, readonly, copy) NSArray<NSString *> *imageTypes API_UNAVAILABLE(macCatalyst);
/// The uniform types of the registered representation classes.
@property (class, readonly, copy) NSArray<NSString *> *imageUnfilteredTypes API_UNAVAILABLE(macCatalyst);
/// Whether a registered representation class can read the pasteboard.
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
/// Whether the image covers any of the test rectangle when drawn into the destination rectangle: a pixel there that is not clear.
- (BOOL)hitTestRect:(NSRect)testRectDestSpace withImageDestinationRect:(NSRect)imageRectDestSpace context:(nullable NSGraphicsContext *)context hints:(nullable NSDictionary<NSImageHintKey, id> *)hints flipped:(BOOL)flipped NS_SWIFT_NAME(hitTest(_:withDestinationRect:context:hints:flipped:)) API_UNAVAILABLE(macCatalyst);
/// The scale a layer showing the image should use: the preferred one, at least 1.
- (CGFloat)recommendedLayerContentsScale:(CGFloat)preferredContentsScale API_UNAVAILABLE(macCatalyst);
/// What a layer shows for the image at the scale: a Core Graphics image drawn at that scale.
- (id)layerContentsForContentsScale:(CGFloat)layerContentsScale API_UNAVAILABLE(macCatalyst);
/// The edges that keep their size when the image is stretched; none by default.
@property NSEdgeInsets capInsets API_UNAVAILABLE(macCatalyst);
/// How the middle of the image fills a larger rectangle: stretched by default, or tiled.
@property NSImageResizingMode resizingMode API_UNAVAILABLE(macCatalyst);
/// The symbol configuration the image was made with; an empty one for other images.
@property (readonly, copy) NSImageSymbolConfiguration *symbolConfiguration API_UNAVAILABLE(macCatalyst);
/// The image for the locale: the image itself, as no representation is chosen by locale.
- (NSImage *)imageWithLocale:(nullable NSLocale *)locale NS_SWIFT_NAME(withLocale(_:)) API_UNAVAILABLE(macCatalyst);
/// The locale the image was asked for; nil, as no representation is chosen by locale.
@property (readonly, nullable, copy) NSLocale *locale API_UNAVAILABLE(macCatalyst);
/// The older pasteboard types of the registered representation classes.
+ (NSArray<NSPasteboardType> *)imageUnfilteredPasteboardTypes API_DEPRECATED("Use +imageUnfilteredTypes instead", macos(10.0, 10.10)) API_UNAVAILABLE(macCatalyst);
/// The uniform types an image is read from.
+ (NSArray<NSPasteboardType> *)readableTypesForPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
/// The image goes on a pasteboard as TIFF.
- (NSArray<NSPasteboardType> *)writableTypesForPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
/// The image as a TIFF file for the TIFF type, nil for any other.
- (nullable id)pasteboardPropertyListForType:(NSPasteboardType)type API_UNAVAILABLE(macCatalyst);
/// The uniform types an image is read from by an item provider.
@property (class, readonly, copy) NSArray<NSString *> *readableTypeIdentifiersForItemProvider API_UNAVAILABLE(macCatalyst);
/// The uniform types the image reader can write the image as.
@property (class, readonly, copy) NSArray<NSString *> *writableTypeIdentifiersForItemProvider API_UNAVAILABLE(macCatalyst);
/// Writes the image as a file of the type and gives the data to the handler.
- (nullable NSProgress *)loadDataWithTypeIdentifier:(NSString *)typeIdentifier forItemProviderCompletionHandler:(void (^)(NSData * _Nullable data, NSError * _Nullable error))completionHandler API_UNAVAILABLE(macCatalyst);
@end

/// Making an image from a pasteboard, a URL, an icon or a symbol in a bundle,
/// and the older ways to draw into one.
@interface NSImage (NSImageReadingServices)
/// The symbol of the name in the bundle's catalog (the main bundle's for nil), for a value from 0 to 1, or nil.
+ (nullable instancetype)imageWithSymbolName:(NSString *)name bundle:(nullable NSBundle *)bundle variableValue:(double)value API_UNAVAILABLE(macCatalyst);
/// An image of the file at the URL, read now; an empty image when it cannot be read.
- (instancetype)initByReferencingURL:(NSURL *)url NS_SWIFT_NAME(init(byReferencing:)) API_UNAVAILABLE(macCatalyst);
/// An image of the pasteboard's image data, or of the image file it names; nil when it has neither.
- (nullable instancetype)initWithPasteboard:(NSPasteboard *)pasteboard API_UNAVAILABLE(macCatalyst);
/// An image of the data, as initWithData: makes it; the orientation the file records is not applied.
- (nullable instancetype)initWithDataIgnoringOrientation:(NSData *)data API_UNAVAILABLE(macCatalyst);
/// An image of the icon, drawn at the usual icon sizes.
- (instancetype)initWithIconRef:(IconRef)iconRef API_DEPRECATED("Use -[NSWorkspace iconForFile:], -[NSWorkspace iconForFiles:], -[NSWorkspace iconForFileType:], or +[NSImage imageNamed:] instead.", macos(10.5, 11.0)) API_UNAVAILABLE(macCatalyst);
/// An image of the pasteboard data of the type.
- (nullable id)initWithPasteboardPropertyList:(id)propertyList ofType:(NSPasteboardType)type API_UNAVAILABLE(macCatalyst);
/// An image of the data, or nil with an error when it is not an image.
+ (nullable instancetype)objectWithItemProviderData:(NSData *)data typeIdentifier:(NSString *)typeIdentifier error:(NSError **)outError API_UNAVAILABLE(macCatalyst);
/// Starts drawing into the image, as lockFocus does.
- (void)lockFocusOnRepresentation:(null_unspecified NSImageRep *)imageRepresentation API_DEPRECATED("Create an image using +[NSImage imageWithSize:flipped:drawingHandler:], and begin your custom drawing with -[NSImageRep drawInRect:] instead.", macos(10.0, 10.6)) API_UNAVAILABLE(macCatalyst);
/// Does nothing: images are not loaded bit by bit.
- (void)cancelIncrementalLoad API_DEPRECATED("This method does not perform any operation on 10.4 or later.", macos(10.0, 10.4)) API_UNAVAILABLE(macCatalyst);
@end

/// Draws a bar from a left or bottom cap, a middle that is tiled along it, and a right or top cap.
extern void NSDrawThreePartImage(NSRect frame, NSImage * _Nullable startCap, NSImage * _Nullable centerFill, NSImage * _Nullable endCap, BOOL vertical, NSCompositingOperation op, CGFloat alphaFraction, BOOL flipped) API_UNAVAILABLE(macCatalyst);
/// Draws a frame from four corners at their size, four edges tiled along the sides, and a middle tiled over the rest.
extern void NSDrawNinePartImage(NSRect frame, NSImage * _Nullable topLeftCorner, NSImage * _Nullable topEdgeFill, NSImage * _Nullable topRightCorner, NSImage * _Nullable leftEdgeFill, NSImage * _Nullable centerFill, NSImage * _Nullable rightEdgeFill, NSImage * _Nullable bottomLeftCorner, NSImage * _Nullable bottomEdgeFill, NSImage * _Nullable bottomRightCorner, NSCompositingOperation op, CGFloat alphaFraction, BOOL flipped) API_UNAVAILABLE(macCatalyst);

NS_ASSUME_NONNULL_END
