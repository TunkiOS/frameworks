#import <Foundation/Foundation.h>
#import <AppKit/NSImageRep.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// How the samples of a bitmap are laid out beyond the plain case, which is
/// the color samples first, the alpha last, and the color premultiplied by it.
typedef NS_OPTIONS(NSUInteger, NSBitmapFormat) {
    /// The alpha sample comes before the color samples.
    NSBitmapFormatAlphaFirst = 1 << 0,
    /// The color samples are not multiplied by the alpha.
    NSBitmapFormatAlphaNonpremultiplied = 1 << 1,
    /// Each sample is a floating-point number.
    NSBitmapFormatFloatingPointSamples = 1 << 2,
} NS_SWIFT_NAME(NSBitmapImageRep.Format);

/// A picture held as raw pixels in memory, in one buffer or in one buffer per
/// channel (planar). This holds and reads the bytes; it neither reads nor
/// writes any image file format. Rows are padded to a multiple of 32 bytes
/// unless the caller says how long a row is. Color access works for 8 and 16
/// bits a sample, in the channel layouts of one to four samples a pixel.
NS_SWIFT_UI_ACTOR
@interface NSBitmapImageRep : NSImageRep

/// Makes a bitmap with its own zeroed buffer, or one over the planes given, which the caller must keep alive. Returns nil if the numbers do not fit together: no pixels, a sample size other than 1, 2, 4, 8, 16 or 32, or a sample count the color space does not have. The size in points starts as the size in pixels.
- (nullable instancetype)initWithBitmapDataPlanes:(unsigned char * _Nullable * _Nullable)planes pixelsWide:(NSInteger)width pixelsHigh:(NSInteger)height bitsPerSample:(NSInteger)bps samplesPerPixel:(NSInteger)spp hasAlpha:(BOOL)alpha isPlanar:(BOOL)isPlanar colorSpaceName:(NSColorSpaceName)colorSpaceName bitmapFormat:(NSBitmapFormat)bitmapFormat bytesPerRow:(NSInteger)rBytes bitsPerPixel:(NSInteger)pBits NS_DESIGNATED_INITIALIZER;
/// The same with the plain bitmap format.
- (nullable instancetype)initWithBitmapDataPlanes:(unsigned char * _Nullable * _Nullable)planes pixelsWide:(NSInteger)width pixelsHigh:(NSInteger)height bitsPerSample:(NSInteger)bps samplesPerPixel:(NSInteger)spp hasAlpha:(BOOL)alpha isPlanar:(BOOL)isPlanar colorSpaceName:(NSColorSpaceName)colorSpaceName bytesPerRow:(NSInteger)rBytes bitsPerPixel:(NSInteger)pBits;

/// Makes a bitmap of the pixels of a CoreGraphics image: eight bits a sample, RGBA with the color multiplied by the alpha, in the image's color space when it is RGB and in sRGB otherwise. The size in points is the size in pixels.
- (instancetype)initWithCGImage:(CGImageRef)cgImage NS_SWIFT_NAME(init(cgImage:));
/// The pixels as a CoreGraphics image, copied when asked for, or nil if the layout cannot be shown by one (planar, or a sample size or color space CoreGraphics has no image for).
@property (nullable, readonly) CGImageRef CGImage NS_RETURNS_INNER_POINTER NS_SWIFT_NAME(cgImage);

/// The layout options.
@property (readonly) NSBitmapFormat bitmapFormat;
/// The number of samples in a pixel.
@property (readonly) NSInteger samplesPerPixel;
/// The bits one pixel takes: all its samples for a chunky bitmap, one sample for a planar one.
@property (readonly) NSInteger bitsPerPixel;
/// The bytes one row takes in a plane.
@property (readonly) NSInteger bytesPerRow;
/// The bytes one plane takes.
@property (readonly) NSInteger bytesPerPlane;
/// The number of planes: one, or one for each sample of a planar bitmap.
@property (readonly) NSInteger numberOfPlanes;
/// Whether each sample has a plane of its own.
@property (readonly, getter=isPlanar) BOOL planar NS_SWIFT_NAME(isPlanar);
/// The first plane's bytes.
@property (nullable, readonly) unsigned char *bitmapData NS_RETURNS_INNER_POINTER;
/// Fills in the pointer to each plane; five slots are written, the unused ones nil.
- (void)getBitmapDataPlanes:(unsigned char * _Nullable * _Nonnull)data;

/// The color of the pixel in the bitmap's own color space, un-premultiplied, or nil if the point is outside it or the layout is not supported. Row 0 is the first row of the buffer.
- (nullable NSColor *)colorAtX:(NSInteger)x y:(NSInteger)y NS_SWIFT_NAME(colorAt(x:y:));
/// Stores the color, premultiplied unless the format says not, truncating each sample. Does nothing outside the bitmap. The color must be in the bitmap's color space.
- (void)setColor:(NSColor *)color atX:(NSInteger)x y:(NSInteger)y NS_SWIFT_NAME(setColor(_:atX:y:));
/// Reads the raw samples of the pixel into the array, one number for each sample.
- (void)getPixel:(NSUInteger *)p atX:(NSInteger)x y:(NSInteger)y NS_SWIFT_NAME(getPixel(_:atX:y:));
/// Writes the raw samples of the pixel from the array.
- (void)setPixel:(NSUInteger *)p atX:(NSInteger)x y:(NSInteger)y NS_SWIFT_NAME(setPixel(_:atX:y:));

@end

NS_ASSUME_NONNULL_END
