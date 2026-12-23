// Contexts: they render an image to memory, buffers, textures, Core Graphics and files, all on the processor.
#import "Internal.h"
#import <IOSurface/IOSurfaceObjC.h>

/// What a context holds.
HIDDEN @interface CIFXContext : NSObject
@property id space, output, target;
@property BOOL linear;
@property CIFormat format;
@end

@implementation CIFXContext
@end

CIFormat CIFXFormatOfTexture(MTLPixelFormat format) {
    switch (format) {
        case MTLPixelFormatBGRA8Unorm: case MTLPixelFormatBGRA8Unorm_sRGB: return kCIFormatBGRA8;
        case MTLPixelFormatRGBA8Unorm: case MTLPixelFormatRGBA8Unorm_sRGB: return kCIFormatRGBA8;
        case MTLPixelFormatRGBA16Unorm: return kCIFormatRGBA16;
        case MTLPixelFormatRGBA16Float: return kCIFormatRGBAh;
        case MTLPixelFormatRGBA32Float: return kCIFormatRGBAf;
        case MTLPixelFormatR8Unorm: return kCIFormatR8;
        case MTLPixelFormatR16Float: return kCIFormatRh;
        case MTLPixelFormatR32Float: return kCIFormatRf;
        default: return 0;
    }
}

// QUIRK: a texture's first row is an image's bottom one, both ways. Seen on macOS 27; pinned by textureTests.

void CIFXReadTexture(id<MTLTexture> texture, void *bytes, NSUInteger rowBytes) {
    NSUInteger height = texture.height;
    for (NSUInteger row = 0; row < height; row++)
        [texture getBytes:(char *)bytes + (height - 1 - row) * rowBytes bytesPerRow:rowBytes fromRegion:MTLRegionMake2D(0, row, texture.width, 1) mipmapLevel:0];
}

void CIFXWriteTexture(id<MTLTexture> texture, const void *bytes, NSUInteger rowBytes, MTLRegion region) {
    for (NSUInteger row = 0; row < region.size.height; row++)
        [texture replaceRegion:MTLRegionMake2D(region.origin.x, region.origin.y + row, region.size.width, 1) mipmapLevel:0
                     withBytes:(const char *)bytes + (region.size.height - 1 - row) * rowBytes bytesPerRow:rowBytes];
}

CGImageRef CIFXCreateCGImage(CIFXNode *node, CGRect rect, CIFormat format, CGColorSpaceRef colorSpace, BOOL linear) {
    if (CGRectIsEmpty(rect) || CGRectIsInfinite(rect) || CGRectIsNull(rect)) return NULL;
    rect = CGRectIntegral(rect);
    // How Core Graphics names the layout of each format.
    uint32_t info;
    if (format == kCIFormatRGBA8) info = kCGImageAlphaPremultipliedLast;
    else if (format == kCIFormatBGRA8) info = kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Little;
    else if (format == kCIFormatARGB8) info = kCGImageAlphaPremultipliedFirst;
    else if (format == kCIFormatRGBX8) info = kCGImageAlphaNoneSkipLast;
    else if (format == kCIFormatRGBA16) info = kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder16Little;
    else if (format == kCIFormatRGBAh) info = kCGImageAlphaPremultipliedLast | kCGBitmapFloatComponents | kCGBitmapByteOrder16Little;
    else if (format == kCIFormatRGBAf) info = kCGImageAlphaPremultipliedLast | kCGBitmapFloatComponents | kCGBitmapByteOrder32Little;
    else if (format == kCIFormatL8) info = kCGImageAlphaNone;
    else return NULL;
    BOOL gray = format == kCIFormatL8;
    CGColorSpaceRef made = gray ? CGColorSpaceCreateDeviceGray() : CGColorSpaceCreateDeviceRGB();
    if (!colorSpace) colorSpace = made;
    CGImageRef image = NULL;
    if (CGColorSpaceGetNumberOfComponents(colorSpace) == (gray ? 1 : 3)) {
        size_t width = rect.size.width, height = rect.size.height, pixel = [CIFXNode bytesPerPixel:format], rowBytes = width * pixel;
        NSMutableData *data = [NSMutableData dataWithLength:rowBytes * height];
        [node render:data.mutableBytes rowBytes:rowBytes x:rect.origin.x y:rect.origin.y width:width height:height format:format colorSpace:colorSpace linear:linear alphaMode:CIRenderDestinationAlphaPremultiplied];
        CGDataProviderRef provider = CGDataProviderCreateWithCFData((__bridge CFDataRef)data);
        image = CGImageCreate(width, height, pixel * 8 / (gray ? 1 : 4), pixel * 8, rowBytes, colorSpace, info, provider, NULL, true, kCGRenderingIntentDefault);
        CGDataProviderRelease(provider);
    }
    CGColorSpaceRelease(made);
    return image;
}

@implementation CIContext

static CIFXContext *State(CIContext *context) { return (__bridge CIFXContext *)context->_priv; }

- (instancetype)initWithOptions:(NSDictionary<CIContextOption, id> *)options {
    if ((self = [super init])) {
        CIFXContext *state = [CIFXContext new];
        id space = options[kCIContextWorkingColorSpace];
        state.linear = YES;
        if (space == NSNull.null) state.linear = NO;
        else if (space) {
            // A space that is sRGB with its curve works on the numbers as they are stored; for all others light is mixed.
            NSString *name = CFBridgingRelease(CGColorSpaceCopyName((__bridge CGColorSpaceRef)space));
            state.linear = !([name isEqual:(id)kCGColorSpaceSRGB] || [name isEqual:(id)kCGColorSpaceExtendedSRGB] || [name isEqual:@"kCGColorSpaceDeviceRGB"]);
            state.space = space;
        } else state.space = CFBridgingRelease(CGColorSpaceCreateWithName(kCGColorSpaceExtendedLinearSRGB));
        id output = options[kCIContextOutputColorSpace];
        if (output != NSNull.null) state.output = output;
        NSNumber *format = options[kCIContextWorkingFormat];
        state.format = format ? format.intValue : kCIFormatRGBAh;
        _priv = (void *)CFBridgingRetain(state);
    }
    return self;
}

- (instancetype)init { return [self initWithOptions:nil]; }
- (void)dealloc { if (_priv) CFRelease(_priv); }

+ (CIContext *)context { return [[self alloc] initWithOptions:nil]; }
+ (CIContext *)contextWithOptions:(NSDictionary<CIContextOption, id> *)options { return [[self alloc] initWithOptions:options]; }

+ (CIContext *)contextWithCGContext:(CGContextRef)cgctx options:(NSDictionary<CIContextOption, id> *)options {
    CIContext *context = [[self alloc] initWithOptions:options];
    State(context).target = (__bridge id)cgctx;
    return context;
}

// The device or queue isn't used: the processor does the work.
+ (CIContext *)contextWithMTLDevice:(id<MTLDevice>)device { return [self contextWithOptions:nil]; }
+ (CIContext *)contextWithMTLDevice:(id<MTLDevice>)device options:(NSDictionary<CIContextOption, id> *)options { return [self contextWithOptions:options]; }
+ (CIContext *)contextWithMTLCommandQueue:(id<MTLCommandQueue>)commandQueue { return [self contextWithOptions:nil]; }
+ (CIContext *)contextWithMTLCommandQueue:(id<MTLCommandQueue>)commandQueue options:(NSDictionary<CIContextOption, id> *)options { return [self contextWithOptions:options]; }

// Nothing is drawn through OpenGL.
+ (CIContext *)contextWithCGLContext:(CGLContextObj)cglctx pixelFormat:(CGLPixelFormatObj)pixelFormat colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIContextOption, id> *)options {
    return [self contextWithOptions:options];
}
+ (CIContext *)contextWithCGLContext:(CGLContextObj)cglctx pixelFormat:(CGLPixelFormatObj)pixelFormat options:(NSDictionary<CIContextOption, id> *)options { return [self contextWithOptions:options]; }

- (BOOL)cifxLinear { return State(self).linear; }
- (CGColorSpaceRef)workingColorSpace { return (__bridge CGColorSpaceRef)State(self).space; }
- (CIFormat)workingFormat { return State(self).format; }

#pragma mark Core Graphics

- (void)drawImage:(CIImage *)image inRect:(CGRect)inRect fromRect:(CGRect)fromRect {
    CGContextRef target = (__bridge CGContextRef)State(self).target;
    CGImageRef made = target ? [self createCGImage:image fromRect:fromRect] : NULL;
    if (made) CGContextDrawImage(target, inRect, made);
    CGImageRelease(made);
}

- (void)drawImage:(CIImage *)image atPoint:(CGPoint)atPoint fromRect:(CGRect)fromRect {
    [self drawImage:image inRect:(CGRect){ atPoint, fromRect.size } fromRect:fromRect];
}

- (CGLayerRef)createCGLayerWithSize:(CGSize)size info:(CFDictionaryRef)info {
    CGContextRef target = (__bridge CGContextRef)State(self).target;
    return target ? CGLayerCreateWithContext(target, size, info) : NULL;
}

- (CGImageRef)createCGImage:(CIImage *)image fromRect:(CGRect)fromRect {
    return [self createCGImage:image fromRect:fromRect format:kCIFormatRGBA8 colorSpace:(__bridge CGColorSpaceRef)State(self).output];
}

- (CGImageRef)createCGImage:(CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace {
    return image ? CIFXCreateCGImage(image.cifxNode, fromRect, format, colorSpace, State(self).linear) : NULL;
}

- (CGImageRef)createCGImage:(CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace deferred:(BOOL)deferred {
    return [self createCGImage:image fromRect:fromRect format:format colorSpace:colorSpace];
}

- (CGImageRef)createCGImage:(CIImage *)image fromRect:(CGRect)fromRect format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace deferred:(BOOL)deferred calculateHDRStats:(BOOL)calculateHDRStats {
    return [self createCGImage:image fromRect:fromRect format:format colorSpace:colorSpace];
}

#pragma mark Memory, buffers and textures

- (void)render:(CIImage *)image toBitmap:(void *)data rowBytes:(ptrdiff_t)rowBytes bounds:(CGRect)bounds format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace {
    if (!image || !data) return;
    bounds = CGRectIntegral(bounds);
    [image.cifxNode render:data rowBytes:rowBytes x:bounds.origin.x y:bounds.origin.y width:bounds.size.width height:bounds.size.height format:format
                colorSpace:colorSpace linear:State(self).linear alphaMode:CIRenderDestinationAlphaPremultiplied];
}

/// Writes the part of an image that is within `bounds` to the same place of a picture whose top row is first.
static void Fill(CIContext *context, CIImage *image, void *base, size_t rowBytes, size_t width, size_t height, CGRect bounds, CIFormat format, CGColorSpaceRef space) {
    bounds = CGRectIntersection(CGRectIntegral(bounds), CGRectMake(0, 0, width, height));
    if (!format || !base || CGRectIsEmpty(bounds)) return;
    char *start = (char *)base + (size_t)(height - CGRectGetMaxY(bounds)) * rowBytes + (size_t)bounds.origin.x * [CIFXNode bytesPerPixel:format];
    [context render:image toBitmap:start rowBytes:rowBytes bounds:bounds format:format colorSpace:space];
}

- (void)render:(CIImage *)image toIOSurface:(IOSurfaceRef)surface bounds:(CGRect)bounds colorSpace:(CGColorSpaceRef)colorSpace {
    if (!surface || IOSurfaceLock(surface, 0, NULL)) return;
    Fill(self, image, IOSurfaceGetBaseAddress(surface), IOSurfaceGetBytesPerRow(surface), IOSurfaceGetWidth(surface), IOSurfaceGetHeight(surface), bounds,
         CIFXFormatOfPixels(IOSurfaceGetPixelFormat(surface)), colorSpace);
    IOSurfaceUnlock(surface, 0, NULL);
}

- (void)render:(CIImage *)image toCVPixelBuffer:(CVPixelBufferRef)buffer {
    if (!buffer) return;
    CGColorSpaceRef own = (CGColorSpaceRef)CVBufferCopyAttachment(buffer, kCVImageBufferCGColorSpaceKey, NULL), space = own;
    if (!own) space = own = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    if (State(self).output) space = (__bridge CGColorSpaceRef)State(self).output;
    [self render:image toCVPixelBuffer:buffer bounds:CGRectMake(0, 0, CVPixelBufferGetWidth(buffer), CVPixelBufferGetHeight(buffer)) colorSpace:space];
    CGColorSpaceRelease(own);
}

- (void)render:(CIImage *)image toCVPixelBuffer:(CVPixelBufferRef)buffer bounds:(CGRect)bounds colorSpace:(CGColorSpaceRef)colorSpace {
    if (!buffer || CVPixelBufferLockBaseAddress(buffer, 0)) return;
    Fill(self, image, CVPixelBufferGetBaseAddress(buffer), CVPixelBufferGetBytesPerRow(buffer), CVPixelBufferGetWidth(buffer), CVPixelBufferGetHeight(buffer), bounds,
         CIFXFormatOfPixels(CVPixelBufferGetPixelFormatType(buffer)), colorSpace);
    CVPixelBufferUnlockBaseAddress(buffer, 0);
}

- (void)render:(CIImage *)image toMTLTexture:(id<MTLTexture>)texture commandBuffer:(id<MTLCommandBuffer>)commandBuffer bounds:(CGRect)bounds colorSpace:(CGColorSpaceRef)colorSpace {
    CIFormat format = texture ? CIFXFormatOfTexture(texture.pixelFormat) : 0;
    bounds = CGRectIntersection(CGRectIntegral(bounds), (CGRect){ bounds.origin, { texture.width, texture.height } });
    if (!format || texture.storageMode == MTLStorageModePrivate || CGRectIsEmpty(bounds)) return;
    NSUInteger width = bounds.size.width, height = bounds.size.height, rowBytes = width * [CIFXNode bytesPerPixel:format];
    NSMutableData *data = [NSMutableData dataWithLength:rowBytes * height];
    [self render:image toBitmap:data.mutableBytes rowBytes:rowBytes bounds:bounds format:format colorSpace:colorSpace];
    CIFXWriteTexture(texture, data.bytes, rowBytes, MTLRegionMake2D(0, 0, width, height));
}

#pragma mark Resources

// Nothing is kept between renders.
- (void)reclaimResources {}
- (void)clearCaches {}
+ (unsigned int)offlineGPUCount { return 0; }
+ (CIContext *)contextForOfflineGPUAtIndex:(unsigned int)index { return nil; }
+ (CIContext *)contextForOfflineGPUAtIndex:(unsigned int)index colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIContextOption, id> *)options sharedContext:(CGLContextObj)sharedContext { return nil; }

// Statistics about brightness aren't gathered.
- (void)calculateHDRStatsForIOSurface:(IOSurfaceRef)surface {}
- (void)calculateHDRStatsForCVPixelBuffer:(CVPixelBufferRef)buffer {}
- (CGImageRef)calculateHDRStatsForCGImage:(CGImageRef)cgimage { return cgimage; }
- (CIImage *)calculateHDRStatsForImage:(CIImage *)image { return image; }

// Blur by depth isn't worked out here.
- (CIFilter *)depthBlurEffectFilterForImageURL:(NSURL *)url options:(NSDictionary *)options { return nil; }
- (CIFilter *)depthBlurEffectFilterForImageData:(NSData *)data options:(NSDictionary *)options { return nil; }
- (CIFilter *)depthBlurEffectFilterForImage:(CIImage *)image disparityImage:(CIImage *)disparityImage portraitEffectsMatte:(CIImage *)portraitEffectsMatte
                                orientation:(CGImagePropertyOrientation)orientation options:(NSDictionary *)options { return nil; }
- (CIFilter *)depthBlurEffectFilterForImage:(CIImage *)image disparityImage:(CIImage *)disparityImage portraitEffectsMatte:(CIImage *)portraitEffectsMatte
                   hairSemanticSegmentation:(CIImage *)hairSemanticSegmentation orientation:(CGImagePropertyOrientation)orientation options:(NSDictionary *)options { return nil; }
- (CIFilter *)depthBlurEffectFilterForImage:(CIImage *)image disparityImage:(CIImage *)disparityImage portraitEffectsMatte:(CIImage *)portraitEffectsMatte
                   hairSemanticSegmentation:(CIImage *)hairSemanticSegmentation glassesMatte:(CIImage *)glassesMatte gainMap:(CIImage *)gainMap
                                orientation:(CGImagePropertyOrientation)orientation options:(NSDictionary *)options { return nil; }

#pragma mark Files

/// An image as the bytes of a file; nil for one without edges or of a format that Image I/O can't take.
static NSData *File(CIContext *context, CIImage *image, CFStringRef type, CIFormat format, CGColorSpaceRef space, NSDictionary *options) {
    CGImageRef made = [context createCGImage:image fromRect:image.extent format:format colorSpace:space];
    if (!made) return nil;
    NSMutableDictionary *properties = [NSMutableDictionary dictionaryWithDictionary:image.properties];
    id quality = options[(id)kCGImageDestinationLossyCompressionQuality];
    if (quality) properties[(id)kCGImageDestinationLossyCompressionQuality] = quality;
    NSMutableData *data = [NSMutableData data];
    CGImageDestinationRef destination = CGImageDestinationCreateWithData((__bridge CFMutableDataRef)data, type, 1, NULL);
    BOOL done = NO;
    if (destination) {
        CGImageDestinationAddImage(destination, made, (__bridge CFDictionaryRef)properties);
        done = CGImageDestinationFinalize(destination);
        CFRelease(destination);
    }
    CGImageRelease(made);
    return done ? data : nil;
}

/// Writes a file, or says why there is none.
static BOOL Write(NSData *data, NSURL *url, NSError **error) { return data ? [data writeToURL:url options:NSDataWritingAtomic error:error] : CIFXFail(error, 1, @"The image can't be written in this format."); }

- (NSData *)TIFFRepresentationOfImage:(CIImage *)image format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options {
    return File(self, image, CFSTR("public.tiff"), format, colorSpace, options);
}

- (NSData *)JPEGRepresentationOfImage:(CIImage *)image colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options {
    BOOL gray = CGColorSpaceGetModel(colorSpace) == kCGColorSpaceModelMonochrome;
    return File(self, image, CFSTR("public.jpeg"), gray ? kCIFormatL8 : kCIFormatRGBX8, colorSpace, options);
}

- (NSData *)HEIFRepresentationOfImage:(CIImage *)image format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options {
    return File(self, image, CFSTR("public.heic"), format, colorSpace, options);
}

- (NSData *)HEIF10RepresentationOfImage:(CIImage *)image colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr {
    NSData *data = File(self, image, CFSTR("public.heic"), kCIFormatRGBA16, colorSpace, options);
    if (!data) CIFXFail(errorPtr, 1, @"The image can't be written in this format.");
    return data;
}

- (NSData *)PNGRepresentationOfImage:(CIImage *)image format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options {
    return File(self, image, CFSTR("public.png"), format, colorSpace, options);
}

- (NSData *)OpenEXRRepresentationOfImage:(CIImage *)image options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr {
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceExtendedLinearSRGB);
    NSData *data = File(self, image, CFSTR("com.ilm.openexr-image"), kCIFormatRGBAh, space, options);
    CGColorSpaceRelease(space);
    if (!data) CIFXFail(errorPtr, 1, @"The image can't be written in this format.");
    return data;
}

- (BOOL)writeTIFFRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr {
    return Write([self TIFFRepresentationOfImage:image format:format colorSpace:colorSpace options:options], url, errorPtr);
}
- (BOOL)writePNGRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr {
    return Write([self PNGRepresentationOfImage:image format:format colorSpace:colorSpace options:options], url, errorPtr);
}
- (BOOL)writeJPEGRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr {
    return Write([self JPEGRepresentationOfImage:image colorSpace:colorSpace options:options], url, errorPtr);
}
- (BOOL)writeHEIFRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr {
    return Write([self HEIFRepresentationOfImage:image format:format colorSpace:colorSpace options:options], url, errorPtr);
}
- (BOOL)writeHEIF10RepresentationOfImage:(CIImage *)image toURL:(NSURL *)url colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr {
    NSData *data = [self HEIF10RepresentationOfImage:image colorSpace:colorSpace options:options error:errorPtr];
    return data && Write(data, url, errorPtr);
}
- (BOOL)writeOpenEXRRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url options:(NSDictionary<CIImageRepresentationOption, id> *)options error:(NSError **)errorPtr {
    NSData *data = [self OpenEXRRepresentationOfImage:image options:options error:errorPtr];
    return data && Write(data, url, errorPtr);
}

@end
