#import <Foundation/Foundation.h>
#import <AppKit/NSImageRep.h>

@class NSColor;

NS_ASSUME_NONNULL_BEGIN

/// The kinds of image file a bitmap can be written as.
typedef NS_ENUM(NSUInteger, NSBitmapImageFileType) {
    /// TIFF.
    NSBitmapImageFileTypeTIFF NS_SWIFT_NAME(tiff),
    /// Windows bitmap.
    NSBitmapImageFileTypeBMP NS_SWIFT_NAME(bmp),
    /// GIF.
    NSBitmapImageFileTypeGIF NS_SWIFT_NAME(gif),
    /// JPEG.
    NSBitmapImageFileTypeJPEG NS_SWIFT_NAME(jpeg),
    /// PNG.
    NSBitmapImageFileTypePNG NS_SWIFT_NAME(png),
    /// JPEG 2000.
    NSBitmapImageFileTypeJPEG2000 NS_SWIFT_NAME(jpeg2000),
} NS_SWIFT_NAME(NSBitmapImageRep.FileType);

/// The name of a property of a bitmap image file.
typedef NSString *NSBitmapImageRepPropertyKey __attribute__((swift_wrapper(struct))) NS_SWIFT_NAME(NSBitmapImageRep.PropertyKey);

/// How the samples of a bitmap are laid out beyond the plain case, which is
/// the color samples first, the alpha last, and the color premultiplied by it.
typedef NS_OPTIONS(NSUInteger, NSBitmapFormat) {
    /// The alpha sample comes before the color samples.
    NSBitmapFormatAlphaFirst = 1 << 0,
    /// The color samples are not multiplied by the alpha.
    NSBitmapFormatAlphaNonpremultiplied = 1 << 1,
    /// Each sample is a floating-point number.
    NSBitmapFormatFloatingPointSamples = 1 << 2,
    /// Samples of sixteen bits have their low byte first.
    NSBitmapFormatSixteenBitLittleEndian = (1 << 8),
    /// Samples of thirty-two bits have their low byte first.
    NSBitmapFormatThirtyTwoBitLittleEndian = (1 << 9),
    /// Samples of sixteen bits have their high byte first.
    NSBitmapFormatSixteenBitBigEndian = (1 << 10),
    /// Samples of thirty-two bits have their high byte first.
    NSBitmapFormatThirtyTwoBitBigEndian = (1 << 11),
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
- (nullable NSColor *)colorAtX:(NSInteger)x y:(NSInteger)y NS_SWIFT_NAME(colorAt(x:y:)) API_UNAVAILABLE(macCatalyst);
/// Stores the color, premultiplied unless the format says not, truncating each sample. Does nothing outside the bitmap. The color must be in the bitmap's color space.
- (void)setColor:(NSColor *)color atX:(NSInteger)x y:(NSInteger)y NS_SWIFT_NAME(setColor(_:atX:y:)) API_UNAVAILABLE(macCatalyst);
/// Reads the raw samples of the pixel into the array, one number for each sample.
- (void)getPixel:(NSUInteger *)p atX:(NSInteger)x y:(NSInteger)y NS_SWIFT_NAME(getPixel(_:atX:y:));
/// Writes the raw samples of the pixel from the array.
- (void)setPixel:(NSUInteger *)p atX:(NSInteger)x y:(NSInteger)y NS_SWIFT_NAME(setPixel(_:atX:y:));

/// Makes a bitmap from the first image in image file data, or nil if the data is not an image.
- (nullable instancetype)initWithData:(NSData *)data;
/// A bitmap from the first image in the data, or nil.
+ (nullable instancetype)imageRepWithData:(NSData *)data NS_SWIFT_NAME(imageRep(with:));
/// A bitmap for each image in the data; empty if it is not an image file.
+ (NSArray<NSImageRep *> *)imageRepsWithData:(NSData *)data NS_SWIFT_NAME(imageReps(with:));
/// The bitmap as an image file of the kind. A lossy kind takes the quality from the NSImageCompressionFactor property, 0 to 1.
- (nullable NSData *)representationUsingType:(NSBitmapImageFileType)storageType properties:(NSDictionary<NSBitmapImageRepPropertyKey, id> *)properties;
/// The bitmap as a TIFF file.
@property (nullable, readonly, copy) NSData *TIFFRepresentation NS_SWIFT_NAME(tiffRepresentation);

@end

/// More of a bitmap.
@interface NSBitmapImageRep (NSBitmapImageRepAdditions)
/// A bitmap of the pixels under the rectangle in the current bitmap context, or nil when there are none.
- (nullable instancetype)initWithFocusedViewRect:(NSRect)rect;
/// The color space the pixels are in.
@property (readonly, strong) NSColorSpace *colorSpace;
@end

@class CIImage, NSColorSpace;

/// Bitmaps from Core Image, TIFF compression, file properties, loading bit
/// by bit, and turning the pixels into other colors and color spaces.
@interface NSBitmapImageRep (NSBitmapImageRepServices)
/// Bitmaps can be read from archives that check classes.
@property (class, readonly) BOOL supportsSecureCoding API_UNAVAILABLE(macCatalyst);
/// A bitmap of what the Core Image image shows over its extent.
- (instancetype)initWithCIImage:(CIImage *)ciImage API_UNAVAILABLE(macCatalyst);
/// The TIFF compression set for the bitmap, none until set; the factor reported is always 0.
- (void)getCompression:(nullable NSTIFFCompression *)compression factor:(nullable float *)factor API_UNAVAILABLE(macCatalyst);
/// Sets the TIFF compression and factor the bitmap is written with.
- (void)setCompression:(NSTIFFCompression)compression factor:(float)factor API_UNAVAILABLE(macCatalyst);
/// The bitmap as a TIFF file compressed the way given.
- (nullable NSData *)TIFFRepresentationUsingCompression:(NSTIFFCompression)comp factor:(float)factor API_UNAVAILABLE(macCatalyst);
/// One TIFF file holding an image for each representation that has pixels.
+ (nullable NSData *)TIFFRepresentationOfImageRepsInArray:(NSArray<NSImageRep *> *)array API_UNAVAILABLE(macCatalyst);
/// One TIFF file of the representations, compressed the way given.
+ (nullable NSData *)TIFFRepresentationOfImageRepsInArray:(NSArray<NSImageRep *> *)array usingCompression:(NSTIFFCompression)comp factor:(float)factor API_UNAVAILABLE(macCatalyst);
/// The TIFF compressions bitmaps can be written with.
+ (void)getTIFFCompressionTypes:(const NSTIFFCompression * _Nullable * _Nonnull)list count:(NSInteger *)numTypes API_UNAVAILABLE(macCatalyst);
/// The name of the TIFF compression, nil for one not known.
+ (nullable NSString *)localizedNameForTIFFCompressionType:(NSTIFFCompression)compression API_UNAVAILABLE(macCatalyst);
/// Whether the bitmap can be written with the compression: the fax ones need one bit gray samples.
- (BOOL)canBeCompressedUsing:(NSTIFFCompression)compression API_UNAVAILABLE(macCatalyst);
/// Maps each pixel's gray level onto the colors: black to the shadow color, the midpoint to the midpoint color, white to the light color.
- (void)colorizeByMappingGray:(CGFloat)midPoint toColor:(nullable NSColor *)midPointColor blackMapping:(nullable NSColor *)shadowColor whiteMapping:(nullable NSColor *)lightColor API_UNAVAILABLE(macCatalyst);
/// An empty bitmap to be filled by incrementalLoadFromData:complete:.
- (instancetype)initForIncrementalLoad API_UNAVAILABLE(macCatalyst);
/// Reads as much of the image file as has arrived: the rows ready so far, or a load status.
- (NSInteger)incrementalLoadFromData:(NSData *)data complete:(BOOL)complete API_UNAVAILABLE(macCatalyst);
/// A new bitmap with the colors converted into the color space, or nil when they cannot be.
- (nullable NSBitmapImageRep *)bitmapImageRepByConvertingToColorSpace:(NSColorSpace *)targetSpace renderingIntent:(NSColorRenderingIntent)renderingIntent API_UNAVAILABLE(macCatalyst);
/// A new bitmap with the same samples read in the color space, or nil when the space has another number of colors.
- (nullable NSBitmapImageRep *)bitmapImageRepByRetaggingWithColorSpace:(NSColorSpace *)newSpace API_UNAVAILABLE(macCatalyst);
/// One image file of the representations, when the kind holds several (TIFF and GIF); else the first.
+ (nullable NSData *)representationOfImageRepsInArray:(NSArray<NSImageRep *> *)imageReps usingType:(NSBitmapImageFileType)storageType properties:(NSDictionary<NSBitmapImageRepPropertyKey, id> *)properties API_UNAVAILABLE(macCatalyst);
/// Sets a property the bitmap is written with; nil takes it away.
- (void)setProperty:(NSBitmapImageRepPropertyKey)property withValue:(nullable id)value API_UNAVAILABLE(macCatalyst);
/// A property set for the bitmap, nil when it has none.
- (nullable id)valueForProperty:(NSBitmapImageRepPropertyKey)property API_UNAVAILABLE(macCatalyst);
/// Another bitmap with a copy of the pixels.
- (id)copyWithZone:(nullable NSZone *)zone API_UNAVAILABLE(macCatalyst);
/// Writes the bitmap as a TIFF file, with its size as the file's resolution.
- (void)encodeWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
@end

/// Reading a bitmap from an archive.
@interface NSBitmapImageRep (NSBitmapImageRepServicesCoding)
/// A bitmap of the archived TIFF file, sized by the resolution it records.
- (nullable instancetype)initWithCoder:(NSCoder *)coder API_UNAVAILABLE(macCatalyst);
@end

NS_ASSUME_NONNULL_END
