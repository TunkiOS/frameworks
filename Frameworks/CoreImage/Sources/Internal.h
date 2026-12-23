// What the Objective-C classes and the Swift behind them share. None of it is exported.
#import <CoreImage/CoreImage.h>
#import <CoreImage/CIImageProcessor.h>
#import <CoreImage/CIPlugIn.h>
#import <CoreVideo/CoreVideo.h>
#import <ImageIO/ImageIO.h>
#import <Metal/Metal.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wunguarded-availability"
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
#pragma clang diagnostic ignored "-Wnullability-completeness"

#define HIDDEN __attribute__((visibility("hidden")))

#pragma mark Swift

/// An image's recipe.
@interface CIFXNode : NSObject
+ (CIFXNode *)empty;
+ (CIFXNode *)colorRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha;
+ (CIFXNode *)bitmap:(const void *)bytes length:(NSInteger)length rowBytes:(NSInteger)rowBytes width:(NSInteger)width height:(NSInteger)height
              format:(int32_t)format colorSpace:(CGColorSpaceRef)colorSpace;
+ (CIFXNode *)image:(CGImageRef)image colorSpace:(CGColorSpaceRef)colorSpace managed:(BOOL)managed;
+ (CIFXNode *)extent:(CGRect)extent rendering:(void (^)(void *bytes, NSInteger rowBytes, NSInteger x, NSInteger y, NSInteger width, NSInteger height, BOOL linear))render;
@property (readonly) CGRect extent;
- (CIFXNode *)transformed:(CGAffineTransform)transform;
- (CIFXNode *)cropped:(CGRect)rect;
- (CIFXNode *)clamped;
- (CIFXNode *)sampledNearest:(BOOL)nearest;
- (CIFXNode *)opaqueIn:(CGRect)rect;
- (CIFXNode *)blurred:(double)sigma;
- (CIFXNode *)premultiplied;
- (CIFXNode *)unpremultiplied;
- (CIFXNode *)curved:(BOOL)encoding;
- (CIFXNode *)lab;
- (CIFXNode *)unlab;
+ (NSString *)kernelName:(NSString *)kernel;
- (CIFXNode *)blended:(NSString *)kernel onto:(CIFXNode *)backdrop;
+ (CGAffineTransform)orientation:(int32_t)orientation size:(CGSize)size;
- (BOOL)render:(void *)bytes rowBytes:(NSInteger)rowBytes x:(NSInteger)x y:(NSInteger)y width:(NSInteger)width height:(NSInteger)height
        format:(int32_t)format colorSpace:(CGColorSpaceRef)colorSpace linear:(BOOL)linear alphaMode:(NSUInteger)alphaMode;
+ (NSInteger)bytesPerPixel:(int32_t)format;
@end

/// A built-in filter.
@interface CIFXFilter : NSObject
+ (CIFXFilter *)named:(NSString *)name;
+ (NSArray<NSString *> *)namesIn:(NSArray<NSString *> *)categories;
+ (NSString *)words:(NSString *)name;
@property (readonly) NSString *name, *displayName, *summary;
@property (readonly) NSArray<NSString *> *categories;
@property (readonly) NSArray<NSDictionary<NSString *, id> *> *inputs;
- (CIFXNode *)output:(NSDictionary<NSString *, id> *)values;
@end

/// Numbers in text.
@interface CIFXText : NSObject
+ (NSArray<NSNumber *> *)numbers:(NSString *)text;
+ (NSArray<NSNumber *> *)color:(NSString *)text;
+ (NSString *)join:(NSArray<NSNumber *> *)values;
@end

#pragma mark Between the classes

/// What a CIImage is made of, kept in its _state.
HIDDEN @interface CIFXImage : NSObject
@property CIFXNode *node;
@property NSDictionary *properties;
@property NSURL *url;
@property id colorSpace, image, pixelBuffer, texture;
@property float headroom, averageLight;
@property BOOL opaque;
@end

@interface CIImage (CIFX)
- (CIFXImage *)cifx;
- (CIFXNode *)cifxNode;
/// An image of a recipe; nil for none.
+ (CIImage *)cifxImage:(CIFXNode *)node;
@end

@interface CIColor (CIFX)
/// Red, green, blue and alpha as sRGB.
- (NSArray<NSNumber *> *)cifxComponents;
@end

@interface CIFilter (CIFX)
/// A built-in filter with its defaults; nil for one that isn't there.
+ (CIFilter *)cifxFilter:(NSString *)name;
/// The same, which answers the accessors of a protocol.
+ (CIFilter *)cifxFilter:(NSString *)name protocol:(Protocol *)protocol;
@end

@interface CIContext (CIFX)
- (BOOL)cifxLinear;
@end

/// The CIFormat for a pixel format of Core Video or IOSurface; 0 for one that isn't known.
HIDDEN extern CIFormat CIFXFormatOfPixels(OSType type);
/// The CIFormat for a pixel format of Metal; 0 for one that isn't known.
HIDDEN extern CIFormat CIFXFormatOfTexture(MTLPixelFormat format);
/// Copies between a texture that the processor can reach and memory whose first row is the texture's last.
HIDDEN extern void CIFXReadTexture(id<MTLTexture> texture, void *bytes, NSUInteger rowBytes);
HIDDEN extern void CIFXWriteTexture(id<MTLTexture> texture, const void *bytes, NSUInteger rowBytes, MTLRegion region);
/// The pixels of a rectangle of an image, as float RGBA in extended sRGB, the top row first.
HIDDEN extern NSMutableData *CIFXPixels(CIFXNode *node, CGRect rect);
/// An image of such pixels.
HIDDEN extern CIFXNode *CIFXNodeOfPixels(NSData *data, CGRect rect);
/// Makes a Core Graphics image of a rectangle, or NULL for an empty one or a format it can't have.
HIDDEN extern CGImageRef CIFXCreateCGImage(CIFXNode *node, CGRect rect, CIFormat format, CGColorSpaceRef colorSpace, BOOL linear) CF_RETURNS_RETAINED;
/// Fills in an error in Core Image's domain. Always NO.
HIDDEN extern BOOL CIFXFail(NSError **error, NSInteger code, NSString *text);
/// The whole pixels that a rectangle touches.
HIDDEN extern CGRect CIFXWhole(CGRect rect);
