// Images: a recipe, and what is known of where it came from.
#import "Internal.h"
#import <IOSurface/IOSurfaceObjC.h>

@implementation CIFXImage
@end

CIFormat CIFXFormatOfPixels(OSType type) {
    switch (type) {
        case kCVPixelFormatType_32BGRA: return kCIFormatBGRA8;
        case kCVPixelFormatType_32RGBA: return kCIFormatRGBA8;
        case kCVPixelFormatType_32ARGB: return kCIFormatARGB8;
        case kCVPixelFormatType_32ABGR: return kCIFormatABGR8;
        case kCVPixelFormatType_64RGBAHalf: return kCIFormatRGBAh;
        case kCVPixelFormatType_128RGBAFloat: return kCIFormatRGBAf;
        case kCVPixelFormatType_OneComponent8: return kCIFormatL8;
        case kCVPixelFormatType_OneComponent16: return kCIFormatL16;
        case kCVPixelFormatType_OneComponent16Half: return kCIFormatLh;
        case kCVPixelFormatType_OneComponent32Float: return kCIFormatLf;
        default: return 0;
    }
}

NSMutableData *CIFXPixels(CIFXNode *node, CGRect rect) {
    NSInteger width = rect.size.width, height = rect.size.height;
    NSMutableData *data = [NSMutableData dataWithLength:width * height * 16];
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceExtendedSRGB);
    [node render:data.mutableBytes rowBytes:width * 16 x:rect.origin.x y:rect.origin.y width:width height:height format:kCIFormatRGBAf colorSpace:space linear:YES alphaMode:CIRenderDestinationAlphaPremultiplied];
    CGColorSpaceRelease(space);
    return data;
}

CIFXNode *CIFXNodeOfPixels(NSData *data, CGRect rect) {
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceExtendedSRGB);
    CIFXNode *node = [CIFXNode bitmap:data.bytes length:data.length rowBytes:rect.size.width * 16 width:rect.size.width height:rect.size.height format:kCIFormatRGBAf colorSpace:space];
    CGColorSpaceRelease(space);
    return [node transformed:CGAffineTransformMakeTranslation(rect.origin.x, rect.origin.y)];
}

@implementation CIImage

- (CIFXImage *)cifx { return (__bridge CIFXImage *)_state; }
- (CIFXNode *)cifxNode { return self.cifx.node; }

static id Made(CIImage *image, CIFXNode *node, void (NS_NOESCAPE ^fill)(CIFXImage *)) {
    if (!node || !(image = [image init])) return nil;
    image.cifx.node = node;
    if (fill) fill(image.cifx);
    return image;
}

+ (CIImage *)cifxImage:(CIFXNode *)node { return Made([CIImage alloc], node, nil); }

- (instancetype)init {
    if ((self = [super init])) {
        CIFXImage *state = [CIFXImage new];
        state.node = [CIFXNode empty];
        _state = (void *)CFBridgingRetain(state);
    }
    return self;
}

- (void)dealloc { if (_state) CFRelease(_state); }

// QUIRK: no header declares these two, and the hint stays NO whatever is set. Observed on macOS 27.0; the public test pins it.
- (BOOL)cacheHint { return NO; }
- (void)setCacheHint:(BOOL)hint {}

/// What the options ask for, done to an image that was just made. The properties go first, for the orientation in them.
static id Finish(CIImage *image, NSDictionary *options) {
    if (!image) return nil;
    CIFXImage *state = image.cifx;
    if ([options[kCIImageProperties] isKindOfClass:NSDictionary.class]) state.properties = options[kCIImageProperties];
    if ([options[kCIImageApplyOrientationProperty] boolValue]) {
        int orientation = [state.properties[(id)kCGImagePropertyOrientation] intValue];
        if (orientation > 1) {
            state.node = [state.node transformed:[CIFXNode orientation:orientation size:state.node.extent.size]];
            state.image = nil;
            NSMutableDictionary *turned = [state.properties mutableCopy];
            turned[(id)kCGImagePropertyOrientation] = @1;
            state.properties = turned;
        }
    }
    if ([options[kCIImageNearestSampling] boolValue]) state.node = [state.node sampledNearest:YES];
    return image;
}

/// The color space an option gives: YES if the image's numbers are to be left alone.
static BOOL Unmanaged(NSDictionary *options) { return options[kCIImageColorSpace] == NSNull.null; }
static CGColorSpaceRef Space(NSDictionary *options, CGColorSpaceRef other) {
    id space = options[kCIImageColorSpace];
    return space && space != NSNull.null ? (__bridge CGColorSpaceRef)space : other;
}

#pragma mark Core Graphics images, files and data

- (instancetype)initWithCGImage:(CGImageRef)image { return [self initWithCGImage:image options:nil]; }

- (instancetype)initWithCGImage:(CGImageRef)image options:(NSDictionary<CIImageOption, id> *)options {
    if (!image) return nil;
    CGColorSpaceRef given = Space(options, NULL);
    uint32_t alpha = CGImageGetAlphaInfo(image);
    return Finish(Made(self, [CIFXNode image:image colorSpace:given managed:!Unmanaged(options)], ^(CIFXImage *state) {
        state.image = (__bridge id)image;
        state.colorSpace = Unmanaged(options) ? nil : (__bridge id)(given ?: CGImageGetColorSpace(image));
        state.opaque = alpha == kCGImageAlphaNone || alpha == kCGImageAlphaNoneSkipLast || alpha == kCGImageAlphaNoneSkipFirst;
    }), options);
}

- (instancetype)initWithCGImageSource:(CGImageSourceRef)source index:(size_t)index options:(NSDictionary<CIImageOption, id> *)dict {
    CGImageRef image = source ? CGImageSourceCreateImageAtIndex(source, index, NULL) : NULL;
    if (!image) return nil;
    NSMutableDictionary *options = [NSMutableDictionary dictionaryWithDictionary:dict];
    if (!options[kCIImageProperties]) options[kCIImageProperties] = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, index, NULL)) ?: @{};
    self = [self initWithCGImage:image options:options];
    CGImageRelease(image);
    return self;
}

- (instancetype)initWithCGLayer:(CGLayerRef)layer { return [self initWithCGLayer:layer options:nil]; }

- (instancetype)initWithCGLayer:(CGLayerRef)layer options:(NSDictionary<CIImageOption, id> *)options {
    CGSize size = layer ? CGLayerGetSize(layer) : CGSizeZero;
    if (size.width < 1 || size.height < 1) return nil;
    CGColorSpaceRef space = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef context = CGBitmapContextCreate(NULL, ceil(size.width), ceil(size.height), 8, 0, space, (uint32_t)kCGImageAlphaPremultipliedLast);
    CGColorSpaceRelease(space);
    if (!context) return nil;
    CGContextDrawLayerAtPoint(context, CGPointZero, layer);
    CGImageRef image = CGBitmapContextCreateImage(context);
    self = [self initWithCGImage:image options:options];
    self.cifx.image = nil;
    CGImageRelease(image);
    CGContextRelease(context);
    return self;
}

- (instancetype)initWithData:(NSData *)data { return [self initWithData:data options:nil]; }

- (instancetype)initWithData:(NSData *)data options:(NSDictionary<CIImageOption, id> *)options {
    CGImageSourceRef source = data ? CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL) : NULL;
    self = [self initWithCGImageSource:source index:0 options:options];
    if (source) CFRelease(source);
    return self;
}

- (instancetype)initWithContentsOfURL:(NSURL *)url { return [self initWithContentsOfURL:url options:nil]; }

- (instancetype)initWithContentsOfURL:(NSURL *)url options:(NSDictionary<CIImageOption, id> *)options {
    CGImageSourceRef source = url ? CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL) : NULL;
    self = [self initWithCGImageSource:source index:0 options:options];
    self.cifx.url = url;
    if (source) CFRelease(source);
    return self;
}

#pragma mark Memory

- (instancetype)initWithBitmapData:(NSData *)data bytesPerRow:(size_t)bytesPerRow size:(CGSize)size format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace {
    return Made(self, data ? [CIFXNode bitmap:data.bytes length:data.length rowBytes:bytesPerRow width:size.width height:size.height format:format colorSpace:colorSpace] : nil,
                ^(CIFXImage *state) { state.colorSpace = (__bridge id)colorSpace; });
}

/// The pixels of a surface, copied now.
static CIFXNode *Surface(IOSurfaceRef surface, size_t plane, CIFormat format, CGColorSpaceRef space) {
    if (!surface || !format || IOSurfaceLock(surface, kIOSurfaceLockReadOnly, NULL)) return nil;
    size_t rowBytes = IOSurfaceGetBytesPerRowOfPlane(surface, plane), height = IOSurfaceGetHeightOfPlane(surface, plane);
    CIFXNode *node = [CIFXNode bitmap:IOSurfaceGetBaseAddressOfPlane(surface, plane) length:rowBytes * height rowBytes:rowBytes
                                width:IOSurfaceGetWidthOfPlane(surface, plane) height:height format:format colorSpace:space];
    IOSurfaceUnlock(surface, kIOSurfaceLockReadOnly, NULL);
    return node;
}

- (instancetype)initWithIOSurface:(IOSurfaceRef)surface { return [self initWithIOSurface:surface options:nil]; }

- (instancetype)initWithIOSurface:(IOSurfaceRef)surface options:(NSDictionary<CIImageOption, id> *)options {
    return [self initWithIOSurface:surface plane:0 format:surface ? CIFXFormatOfPixels(IOSurfaceGetPixelFormat(surface)) : 0 options:options];
}

- (instancetype)initWithIOSurface:(IOSurfaceRef)surface plane:(size_t)plane format:(CIFormat)format options:(NSDictionary<CIImageOption, id> *)options {
    CGColorSpaceRef standard = CGColorSpaceCreateWithName(kCGColorSpaceSRGB), space = Unmanaged(options) ? NULL : Space(options, standard);
    self = Finish(Made(self, Surface(surface, plane, format, space), ^(CIFXImage *state) { state.colorSpace = (__bridge id)space; }), options);
    CGColorSpaceRelease(standard);
    return self;
}

- (instancetype)initWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer { return [self initWithCVPixelBuffer:pixelBuffer options:nil]; }

- (instancetype)initWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer options:(NSDictionary<CIImageOption, id> *)options {
    CIFormat format = pixelBuffer ? CIFXFormatOfPixels(CVPixelBufferGetPixelFormatType(pixelBuffer)) : 0;
    if (!format || CVPixelBufferLockBaseAddress(pixelBuffer, kCVPixelBufferLock_ReadOnly)) return nil;
    CGColorSpaceRef standard = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGColorSpaceRef own = (CGColorSpaceRef)CVBufferCopyAttachment(pixelBuffer, kCVImageBufferCGColorSpaceKey, NULL);
    CGColorSpaceRef space = Unmanaged(options) ? NULL : Space(options, own ?: standard);
    size_t rowBytes = CVPixelBufferGetBytesPerRow(pixelBuffer), height = CVPixelBufferGetHeight(pixelBuffer);
    CIFXNode *node = [CIFXNode bitmap:CVPixelBufferGetBaseAddress(pixelBuffer) length:rowBytes * height rowBytes:rowBytes
                                width:CVPixelBufferGetWidth(pixelBuffer) height:height format:format colorSpace:space];
    CVPixelBufferUnlockBaseAddress(pixelBuffer, kCVPixelBufferLock_ReadOnly);
    self = Finish(Made(self, node, ^(CIFXImage *state) { state.colorSpace = (__bridge id)space; state.pixelBuffer = (__bridge id)pixelBuffer; }), options);
    CGColorSpaceRelease(standard);
    CGColorSpaceRelease(own);
    return self;
}

- (instancetype)initWithCVImageBuffer:(CVImageBufferRef)imageBuffer { return [self initWithCVPixelBuffer:imageBuffer options:nil]; }
- (instancetype)initWithCVImageBuffer:(CVImageBufferRef)imageBuffer options:(NSDictionary<CIImageOption, id> *)options { return [self initWithCVPixelBuffer:imageBuffer options:options]; }

- (instancetype)initWithMTLTexture:(id<MTLTexture>)texture options:(NSDictionary<CIImageOption, id> *)options {
    CIFormat format = texture ? CIFXFormatOfTexture(texture.pixelFormat) : 0;
    if (!format || texture.storageMode == MTLStorageModePrivate) return nil;
    NSUInteger width = texture.width, height = texture.height, rowBytes = width * [CIFXNode bytesPerPixel:format];
    NSMutableData *data = [NSMutableData dataWithLength:rowBytes * height];
    CIFXReadTexture(texture, data.mutableBytes, rowBytes);
    CGColorSpaceRef standard = CGColorSpaceCreateWithName(kCGColorSpaceSRGB), space = Unmanaged(options) ? NULL : Space(options, standard);
    CIFXNode *node = [CIFXNode bitmap:data.bytes length:data.length rowBytes:rowBytes width:width height:height format:format colorSpace:space];
    self = Finish(Made(self, node, ^(CIFXImage *state) { state.colorSpace = (__bridge id)space; state.texture = texture; }), options);
    CGColorSpaceRelease(standard);
    return self;
}

/// The provider is asked once, for all of the image, when it is first rendered.
- (instancetype)initWithImageProvider:(id)provider size:(size_t)width :(size_t)height format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageOption, id> *)options {
    NSInteger rowBytes = (width * [CIFXNode bytesPerPixel:format] + 63) / 64 * 64;
    id info = options[kCIImageProviderUserInfo], space = (__bridge id)colorSpace;
    if (!provider || !rowBytes || !height) return nil;
    __block CIFXNode *loaded;
    NSLock *lock = [NSLock new];
    CIFXNode *node = [CIFXNode extent:CGRectMake(0, 0, width, height)
                            rendering:^(void *bytes, NSInteger row, NSInteger x, NSInteger y, NSInteger w, NSInteger h, BOOL linear) {
        [lock lock];
        if (!loaded) {
            NSMutableData *data = [NSMutableData dataWithLength:rowBytes * height];
            if ([provider respondsToSelector:@selector(provideImageData:bytesPerRow:origin::size::userInfo:)])
                [provider provideImageData:data.mutableBytes bytesPerRow:rowBytes origin:0 :0 size:width :height userInfo:info];
            loaded = [CIFXNode bitmap:data.bytes length:data.length rowBytes:rowBytes width:width height:height format:format colorSpace:(__bridge CGColorSpaceRef)space];
        }
        [lock unlock];
        [loaded render:bytes rowBytes:row x:x y:y width:w height:h format:kCIFormatRGBAf colorSpace:NULL linear:linear alphaMode:CIRenderDestinationAlphaPremultiplied];
    }];
    return Finish(Made(self, node, ^(CIFXImage *state) { state.colorSpace = space; }), options);
}

+ (CIImage *)imageWithImageProvider:(id)provider size:(size_t)width :(size_t)height format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace options:(NSDictionary<CIImageOption, id> *)options {
    return [[self alloc] initWithImageProvider:provider size:width :height format:format colorSpace:colorSpace options:options];
}

// There is no OpenGL here to read a texture from.
- (instancetype)initWithTexture:(unsigned int)name size:(CGSize)size flipped:(BOOL)flipped colorSpace:(CGColorSpaceRef)colorSpace { return [self init]; }
- (instancetype)initWithTexture:(unsigned int)name size:(CGSize)size flipped:(BOOL)flipped options:(NSDictionary<CIImageOption, id> *)options { return [self init]; }

- (instancetype)initWithColor:(CIColor *)color {
    NSArray<NSNumber *> *c = color.cifxComponents;
    return Made(self, c ? [CIFXNode colorRed:c[0].doubleValue green:c[1].doubleValue blue:c[2].doubleValue alpha:c[3].doubleValue] : nil,
                ^(CIFXImage *state) { state.opaque = c[3].doubleValue >= 1; });
}

#pragma mark Factories

+ (CIImage *)imageWithCGImage:(CGImageRef)image { return [[self alloc] initWithCGImage:image]; }
+ (CIImage *)imageWithCGImage:(CGImageRef)image options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithCGImage:image options:options]; }
+ (CIImage *)imageWithCGImageSource:(CGImageSourceRef)source index:(size_t)index options:(NSDictionary<CIImageOption, id> *)dict { return [[self alloc] initWithCGImageSource:source index:index options:dict]; }
+ (CIImage *)imageWithCGLayer:(CGLayerRef)layer { return [[self alloc] initWithCGLayer:layer]; }
+ (CIImage *)imageWithCGLayer:(CGLayerRef)layer options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithCGLayer:layer options:options]; }
+ (CIImage *)imageWithBitmapData:(NSData *)data bytesPerRow:(size_t)bytesPerRow size:(CGSize)size format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace {
    return [[self alloc] initWithBitmapData:data bytesPerRow:bytesPerRow size:size format:format colorSpace:colorSpace];
}
+ (CIImage *)imageWithTexture:(unsigned int)name size:(CGSize)size flipped:(BOOL)flipped colorSpace:(CGColorSpaceRef)colorSpace { return [[self alloc] initWithTexture:name size:size flipped:flipped colorSpace:colorSpace]; }
+ (CIImage *)imageWithTexture:(unsigned int)name size:(CGSize)size flipped:(BOOL)flipped options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithTexture:name size:size flipped:flipped options:options]; }
+ (CIImage *)imageWithMTLTexture:(id<MTLTexture>)texture options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithMTLTexture:texture options:options]; }
+ (CIImage *)imageWithContentsOfURL:(NSURL *)url { return [[self alloc] initWithContentsOfURL:url]; }
+ (CIImage *)imageWithContentsOfURL:(NSURL *)url options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithContentsOfURL:url options:options]; }
+ (CIImage *)imageWithData:(NSData *)data { return [[self alloc] initWithData:data]; }
+ (CIImage *)imageWithData:(NSData *)data options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithData:data options:options]; }
+ (CIImage *)imageWithCVImageBuffer:(CVImageBufferRef)imageBuffer { return [[self alloc] initWithCVImageBuffer:imageBuffer]; }
+ (CIImage *)imageWithCVImageBuffer:(CVImageBufferRef)imageBuffer options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithCVImageBuffer:imageBuffer options:options]; }
+ (CIImage *)imageWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer { return [[self alloc] initWithCVPixelBuffer:pixelBuffer]; }
+ (CIImage *)imageWithCVPixelBuffer:(CVPixelBufferRef)pixelBuffer options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithCVPixelBuffer:pixelBuffer options:options]; }
+ (CIImage *)imageWithIOSurface:(IOSurfaceRef)surface { return [[self alloc] initWithIOSurface:surface]; }
+ (CIImage *)imageWithIOSurface:(IOSurfaceRef)surface options:(NSDictionary<CIImageOption, id> *)options { return [[self alloc] initWithIOSurface:surface options:options]; }
+ (CIImage *)imageWithColor:(CIColor *)color { return [[self alloc] initWithColor:color]; }
+ (CIImage *)emptyImage { return [[self alloc] init]; }

#define NAMED(name) + (CIImage *)name##Image { return [CIImage imageWithColor:CIColor.name##Color]; }
NAMED(black)
NAMED(white)
NAMED(gray)
NAMED(red)
NAMED(green)
NAMED(blue)
NAMED(cyan)
NAMED(magenta)
NAMED(yellow)
NAMED(clear)

#pragma mark Changes

- (CIImage *)imageByApplyingTransform:(CGAffineTransform)matrix { return [CIImage cifxImage:[self.cifxNode transformed:matrix]]; }
- (CIImage *)imageByApplyingTransform:(CGAffineTransform)matrix highQualityDownsample:(BOOL)highQualityDownsample { return [self imageByApplyingTransform:matrix]; }

- (CGAffineTransform)imageTransformForOrientation:(int)orientation {
    // QUIRK: the transform supposes that the image's corner is the origin, wherever it is. Seen on macOS 27 with an
    // image moved away from the origin; pinned by orientationTests.
    return [CIFXNode orientation:orientation size:self.extent.size];
}

- (CIImage *)imageByApplyingOrientation:(int)orientation { return [self imageByApplyingTransform:[self imageTransformForOrientation:orientation]]; }
- (CIImage *)imageByApplyingCGOrientation:(CGImagePropertyOrientation)orientation { return [self imageByApplyingOrientation:(int)orientation]; }
- (CGAffineTransform)imageTransformForCGOrientation:(CGImagePropertyOrientation)orientation { return [self imageTransformForOrientation:(int)orientation]; }
- (CIImage *)imageByCompositingOverImage:(CIImage *)dest { return [CIImage cifxImage:[self.cifxNode blended:@"sourceOver" onto:dest.cifxNode ?: [CIFXNode empty]]]; }
- (CIImage *)imageByCroppingToRect:(CGRect)rect { return [CIImage cifxImage:[self.cifxNode cropped:rect]]; }
- (CIImage *)imageByClampingToExtent { return [CIImage cifxImage:[self.cifxNode clamped]]; }
- (CIImage *)imageByClampingToRect:(CGRect)rect { return [CIImage cifxImage:[[self.cifxNode cropped:rect] clamped]]; }

- (CIImage *)imageByApplyingFilter:(NSString *)filterName withInputParameters:(NSDictionary<NSString *, id> *)params {
    CIFilter *filter = [CIFilter filterWithName:filterName];
    if (!filter) return [CIImage emptyImage];
    [filter setValue:self forKey:kCIInputImageKey];
    [params enumerateKeysAndObjectsUsingBlock:^(NSString *key, id value, BOOL *stop) { [filter setValue:value forKey:key]; }];
    return filter.outputImage ?: [CIImage emptyImage];
}

- (CIImage *)imageByApplyingFilter:(NSString *)filterName { return [self imageByApplyingFilter:filterName withInputParameters:nil]; }

/// The curve of the space, if it has one; its primaries are taken to be those of the working space.
static CIImage *Matched(CIImage *image, CGColorSpaceRef space, BOOL encoding) {
    NSString *name = space ? CFBridgingRelease(CGColorSpaceCopyName(space)) : nil;
    return [name containsString:@"Linear"] ? image : [CIImage cifxImage:[image.cifxNode curved:encoding]];
}

- (CIImage *)imageByColorMatchingColorSpaceToWorkingSpace:(CGColorSpaceRef)colorSpace { return Matched(self, colorSpace, NO); }
- (CIImage *)imageByColorMatchingWorkingSpaceToColorSpace:(CGColorSpaceRef)colorSpace { return Matched(self, colorSpace, YES); }
- (CIImage *)imageByConvertingWorkingSpaceToLab { return [CIImage cifxImage:[self.cifxNode lab]]; }
- (CIImage *)imageByConvertingLabToWorkingSpace { return [CIImage cifxImage:[self.cifxNode unlab]]; }
- (CIImage *)imageByPremultiplyingAlpha { return [CIImage cifxImage:[self.cifxNode premultiplied]]; }
- (CIImage *)imageByUnpremultiplyingAlpha { return [CIImage cifxImage:[self.cifxNode unpremultiplied]]; }
- (CIImage *)imageBySettingAlphaOneInExtent:(CGRect)extent { return [CIImage cifxImage:[self.cifxNode opaqueIn:extent]]; }
- (CIImage *)imageByApplyingGaussianBlurWithSigma:(double)sigma { return [CIImage cifxImage:[self.cifxNode blurred:sigma]]; }
- (CIImage *)imageBySamplingLinear { return [CIImage cifxImage:[self.cifxNode sampledNearest:NO]]; }
- (CIImage *)imageBySamplingNearest { return [CIImage cifxImage:[self.cifxNode sampledNearest:YES]]; }

/// The same picture with something else known of it.
- (CIImage *)same:(void (NS_NOESCAPE ^)(CIFXImage *))change {
    CIFXImage *from = self.cifx;
    return Made([CIImage alloc], from.node, ^(CIFXImage *to) {
        to.properties = from.properties; to.url = from.url; to.colorSpace = from.colorSpace; to.opaque = from.opaque;
        to.headroom = from.headroom; to.averageLight = from.averageLight;
        change(to);
    });
}

- (CIImage *)imageBySettingProperties:(NSDictionary *)properties { return [self same:^(CIFXImage *state) { state.properties = [properties copy]; }]; }
- (CIImage *)imageBySettingContentHeadroom:(float)headroom { return [self same:^(CIFXImage *state) { state.headroom = headroom; }]; }
- (CIImage *)imageBySettingContentAverageLightLevel:(float)average { return [self same:^(CIFXImage *state) { state.averageLight = average; }]; }

// Nothing is kept between renders, so there is nothing to be told about it.
- (CIImage *)imageByInsertingIntermediate { return self; }
- (CIImage *)imageByInsertingIntermediate:(BOOL)cache { return self; }
- (CIImage *)imageByInsertingTiledIntermediate { return self; }
// Gain maps are not applied.
- (CIImage *)imageByApplyingGainMap:(CIImage *)gainmap { return self; }
- (CIImage *)imageByApplyingGainMap:(CIImage *)gainmap headroom:(float)headroom { return self; }

#pragma mark What is known

- (CGRect)extent { return self.cifxNode.extent; }
- (BOOL)isOpaque { return self.cifx.opaque; }
- (NSDictionary<NSString *, id> *)properties { return self.cifx.properties; }
- (CIFilterShape *)definition { return [CIFilterShape shapeWithRect:self.extent]; }
- (NSURL *)url { return self.cifx.url; }
- (CGColorSpaceRef)colorSpace { return (__bridge CGColorSpaceRef)self.cifx.colorSpace; }
- (float)contentHeadroom { return self.cifx.headroom; }
- (float)contentAverageLightLevel { return self.cifx.averageLight; }
- (CVPixelBufferRef)pixelBuffer { return (__bridge CVPixelBufferRef)self.cifx.pixelBuffer; }
- (CGImageRef)CGImage { return (__bridge CGImageRef)self.cifx.image; }
- (id<MTLTexture>)metalTexture { return self.cifx.texture; }
- (CGRect)regionOfInterestForImage:(CIImage *)image inRect:(CGRect)rect { return rect; }

- (NSString *)description {
    CGRect r = self.extent;
    return [NSString stringWithFormat:@"<CIImage: %p extent [%g %g %g %g]>", self, r.origin.x, r.origin.y, r.size.width, r.size.height];
}

#pragma mark Copies and archives

- (id)copyWithZone:(NSZone *)zone { return self; }
+ (BOOL)supportsSecureCoding { return YES; }

/// The archive has the pixels as float RGBA in sRGB; an image without edges has those of one pixel.
- (void)encodeWithCoder:(NSCoder *)coder {
    CGRect extent = self.extent;
    if (CGRectIsEmpty(extent)) return;
    BOOL endless = CGRectIsInfinite(extent);
    CGRect area = endless ? CGRectMake(0, 0, 1, 1) : CGRectIntegral(extent);
    [coder encodeObject:CIFXPixels(self.cifxNode, area) forKey:@"pixels"];
    [coder encodeRect:area forKey:@"extent"];
    [coder encodeBool:endless forKey:@"endless"];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    NSData *data = [coder decodeObjectOfClass:NSData.class forKey:@"pixels"];
    if (!data) return [self init];
    CGRect area = [coder decodeRectForKey:@"extent"];
    if (!(area.size.width >= 1 && area.size.height >= 1 && area.size.width < 1e6 && area.size.height < 1e6)) return nil;
    CIFXNode *node = CIFXNodeOfPixels(data, area);
    return Made(self, [coder decodeBoolForKey:@"endless"] ? [node clamped] : node, nil);
}

@end

#pragma mark Not worked out here

@implementation CIImage (AutoAdjustment)
- (NSArray<CIFilter *> *)autoAdjustmentFilters { return @[]; }
- (NSArray<CIFilter *> *)autoAdjustmentFiltersWithOptions:(NSDictionary<CIImageAutoAdjustmentOption, id> *)options { return @[]; }
@end

@implementation CIImage (AVDepthData)
- (AVDepthData *)depthData { return nil; }
- (instancetype)initWithDepthData:(AVDepthData *)data options:(NSDictionary<NSString *, id> *)options { return nil; }
- (instancetype)initWithDepthData:(AVDepthData *)data { return nil; }
+ (instancetype)imageWithDepthData:(AVDepthData *)data options:(NSDictionary<NSString *, id> *)options { return nil; }
+ (instancetype)imageWithDepthData:(AVDepthData *)data { return nil; }
@end

@implementation CIImage (AVPortraitEffectsMatte)
- (AVPortraitEffectsMatte *)portraitEffectsMatte { return nil; }
- (instancetype)initWithPortaitEffectsMatte:(AVPortraitEffectsMatte *)matte options:(NSDictionary<CIImageOption, id> *)options { return nil; }
- (instancetype)initWithPortaitEffectsMatte:(AVPortraitEffectsMatte *)matte { return nil; }
+ (instancetype)imageWithPortaitEffectsMatte:(AVPortraitEffectsMatte *)matte options:(NSDictionary<CIImageOption, id> *)options { return nil; }
+ (instancetype)imageWithPortaitEffectsMatte:(AVPortraitEffectsMatte *)matte { return nil; }
@end

@implementation CIImage (AVSemanticSegmentationMatte)
- (AVSemanticSegmentationMatte *)semanticSegmentationMatte { return nil; }
- (instancetype)initWithSemanticSegmentationMatte:(AVSemanticSegmentationMatte *)matte options:(NSDictionary<CIImageOption, id> *)options { return nil; }
- (instancetype)initWithSemanticSegmentationMatte:(AVSemanticSegmentationMatte *)matte { return nil; }
+ (instancetype)imageWithSemanticSegmentationMatte:(AVSemanticSegmentationMatte *)matte options:(NSDictionary<CIImageOption, id> *)options { return nil; }
+ (instancetype)imageWithSemanticSegmentationMatte:(AVSemanticSegmentationMatte *)matte { return nil; }
@end
