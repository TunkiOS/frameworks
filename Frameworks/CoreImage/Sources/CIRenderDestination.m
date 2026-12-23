// Destinations, and the tasks that render to them. The work is done by the time a task is handed out.
#import "Internal.h"
#import <IOSurface/IOSurfaceObjC.h>

/// What a destination holds: one of the four places, and how to write there.
HIDDEN @interface CIFXDestination : NSObject
@property NSUInteger width, height, rowBytes;
@property CIFormat format;
@property void *bytes;
@property id pixelBuffer, colorSpace;
@property IOSurface *surface;
@property id<MTLTexture> texture;
@property (copy) id<MTLTexture> (^provider)(void);
@property CIRenderDestinationAlphaMode alphaMode;
@property BOOL flipped, dithered, clamped, blendsInDestination;
@property CIBlendKernel *kernel;
@property NSURL *trace;
@end

@implementation CIFXDestination
@end

@interface CIRenderDestination (CIFX)
- (CIFXDestination *)cifx;
@end

@implementation CIRenderDestination

- (CIFXDestination *)cifx { return (__bridge CIFXDestination *)_priv; }

static id Made(CIRenderDestination *destination, NSUInteger width, NSUInteger height, CIFormat format, void (NS_NOESCAPE ^fill)(CIFXDestination *)) {
    destination = [destination init];
    CIFXDestination *state = destination.cifx;
    state.width = width;
    state.height = height;
    state.format = format;
    // Whole numbers can't hold what is outside 0...1.
    state.clamped = !(format == kCIFormatRGBAh || format == kCIFormatRGBAf || format == kCIFormatRh || format == kCIFormatRf || format == kCIFormatLh || format == kCIFormatLf);
    fill(state);
    return destination;
}

- (instancetype)init {
    if ((self = [super init])) {
        CIFXDestination *state = [CIFXDestination new];
        state.alphaMode = CIRenderDestinationAlphaPremultiplied;
        state.flipped = YES;
        state.colorSpace = CFBridgingRelease(CGColorSpaceCreateWithName(kCGColorSpaceSRGB));
        _priv = (void *)CFBridgingRetain(state);
    }
    return self;
}

- (void)dealloc { if (_priv) CFRelease(_priv); }

- (instancetype)initWithPixelBuffer:(CVPixelBufferRef)pixelBuffer {
    return Made(self, CVPixelBufferGetWidth(pixelBuffer), CVPixelBufferGetHeight(pixelBuffer), CIFXFormatOfPixels(CVPixelBufferGetPixelFormatType(pixelBuffer)), ^(CIFXDestination *state) {
        state.pixelBuffer = (__bridge id)pixelBuffer;
        id own = CFBridgingRelease(CVBufferCopyAttachment(pixelBuffer, kCVImageBufferCGColorSpaceKey, NULL));
        if (own) state.colorSpace = own;
    });
}

- (instancetype)initWithIOSurface:(IOSurface *)surface {
    return Made(self, surface.width, surface.height, CIFXFormatOfPixels(surface.pixelFormat), ^(CIFXDestination *state) { state.surface = surface; });
}

- (instancetype)initWithMTLTexture:(id<MTLTexture>)texture commandBuffer:(id<MTLCommandBuffer>)commandBuffer {
    return Made(self, texture.width, texture.height, CIFXFormatOfTexture(texture.pixelFormat), ^(CIFXDestination *state) { state.texture = texture; state.flipped = NO; });
}

- (instancetype)initWithWidth:(NSUInteger)width height:(NSUInteger)height pixelFormat:(MTLPixelFormat)pixelFormat commandBuffer:(id<MTLCommandBuffer>)commandBuffer mtlTextureProvider:(id<MTLTexture> (^)(void))block {
    return Made(self, width, height, CIFXFormatOfTexture(pixelFormat), ^(CIFXDestination *state) { state.provider = block; state.flipped = NO; });
}

// There is no OpenGL here to write a texture with, so rendering to it fails.
- (instancetype)initWithGLTexture:(unsigned int)texture target:(unsigned int)target width:(NSUInteger)width height:(NSUInteger)height {
    return Made(self, width, height, 0, ^(CIFXDestination *state) {});
}

- (instancetype)initWithBitmapData:(void *)data width:(NSUInteger)width height:(NSUInteger)height bytesPerRow:(NSUInteger)bytesPerRow format:(CIFormat)format {
    return Made(self, width, height, format, ^(CIFXDestination *state) { state.bytes = data; state.rowBytes = bytesPerRow; });
}

- (NSUInteger)width { return self.cifx.width; }
- (NSUInteger)height { return self.cifx.height; }
- (CIRenderDestinationAlphaMode)alphaMode { return self.cifx.alphaMode; }
- (void)setAlphaMode:(CIRenderDestinationAlphaMode)value { self.cifx.alphaMode = value; }
- (BOOL)isFlipped { return self.cifx.flipped; }
- (void)setFlipped:(BOOL)value { self.cifx.flipped = value; }
- (BOOL)isDithered { return self.cifx.dithered; }
- (void)setDithered:(BOOL)value { self.cifx.dithered = value; }
- (BOOL)isClamped { return self.cifx.clamped; }
- (void)setClamped:(BOOL)value { self.cifx.clamped = value; }
- (CGColorSpaceRef)colorSpace { return (__bridge CGColorSpaceRef)self.cifx.colorSpace; }
- (void)setColorSpace:(CGColorSpaceRef)value { self.cifx.colorSpace = (__bridge id)value; }
- (CIBlendKernel *)blendKernel { return self.cifx.kernel; }
- (void)setBlendKernel:(CIBlendKernel *)value { self.cifx.kernel = value; }
- (BOOL)blendsInDestinationColorSpace { return self.cifx.blendsInDestination; }
- (void)setBlendsInDestinationColorSpace:(BOOL)value { self.cifx.blendsInDestination = value; }
- (NSURL *)captureTraceURL { return self.cifx.trace; }
- (void)setCaptureTraceURL:(NSURL *)value { self.cifx.trace = value; }

@end

@implementation CIRenderInfo

/// The object keeps the seconds that a render took and the pixels it wrote.
typedef struct { NSTimeInterval seconds; NSInteger pixels; } Work;

- (instancetype)initWithWork:(Work)work {
    if ((self = [super init])) {
        _priv = malloc(sizeof(Work));
        *(Work *)_priv = work;
    }
    return self;
}

- (instancetype)init { return [self initWithWork:(Work){ 0, 0 }]; }
- (void)dealloc { free(_priv); }
- (NSTimeInterval)kernelExecutionTime { return ((Work *)_priv)->seconds; }
- (NSTimeInterval)kernelCompileTime { return 0; }
- (NSInteger)passCount { return ((Work *)_priv)->pixels > 0; }
- (NSInteger)pixelsProcessed { return ((Work *)_priv)->pixels; }

@end

@implementation CIRenderTask

- (instancetype)initWithInfo:(CIRenderInfo *)info {
    if ((self = [super init])) _priv = (void *)CFBridgingRetain(info);
    return self;
}

- (void)dealloc { if (_priv) CFRelease(_priv); }
- (NSInteger)plannedPixelsProcessed { return ((__bridge CIRenderInfo *)_priv).pixelsProcessed; }
- (NSInteger)plannedPixelsOverdrawn { return 0; }
- (NSInteger)plannedPassCount { return ((__bridge CIRenderInfo *)_priv).passCount; }
/// The pixels are held as four floats each.
- (NSInteger)plannedPeakMemory { return self.plannedPixelsProcessed * 16; }
- (CIRenderInfo *)waitUntilCompletedAndReturnError:(NSError **)error { return (__bridge CIRenderInfo *)_priv; }

@end

@implementation CIContext (CIRenderDestination)

static CIRenderTask *Task(NSTimeInterval seconds, CGRect area) {
    return [[CIRenderTask alloc] initWithInfo:[[CIRenderInfo alloc] initWithWork:(Work){ seconds, CGRectIsEmpty(area) ? 0 : area.size.width * area.size.height }]];
}

/// Hands out the destination's memory with the top row first, and puts it where it belongs afterwards; NO if there is none.
static BOOL WithMemory(CIFXDestination *state, void (NS_NOESCAPE ^body)(char *base, size_t rowBytes)) {
    if (!state.format) return NO;
    if (state.bytes) {
        body(state.bytes, state.rowBytes);
    } else if (state.pixelBuffer) {
        CVPixelBufferRef buffer = (__bridge CVPixelBufferRef)state.pixelBuffer;
        if (CVPixelBufferLockBaseAddress(buffer, 0)) return NO;
        body(CVPixelBufferGetBaseAddress(buffer), CVPixelBufferGetBytesPerRow(buffer));
        CVPixelBufferUnlockBaseAddress(buffer, 0);
    } else if (state.surface) {
        if ([state.surface lockWithOptions:0 seed:NULL]) return NO;
        body(state.surface.baseAddress, state.surface.bytesPerRow);
        [state.surface unlockWithOptions:0 seed:NULL];
    } else {
        id<MTLTexture> texture = state.texture ?: (state.provider ? state.provider() : nil);
        if (!texture || texture.storageMode == MTLStorageModePrivate) return NO;
        size_t rowBytes = state.width * [CIFXNode bytesPerPixel:state.format];
        NSMutableData *data = [NSMutableData dataWithLength:rowBytes * state.height];
        MTLRegion all = MTLRegionMake2D(0, 0, state.width, state.height);
        [texture getBytes:data.mutableBytes bytesPerRow:rowBytes fromRegion:all mipmapLevel:0];
        body(data.mutableBytes, rowBytes);
        [texture replaceRegion:all mipmapLevel:0 withBytes:data.bytes bytesPerRow:rowBytes];
    }
    return YES;
}

/// The part of the destination that a render writes.
static CGRect Area(CIFXDestination *state, CIImage *image, CGRect from, CGPoint point) {
    CGRect whole = CGRectMake(0, 0, state.width, state.height), part = CGRectIntersection(from, image.extent);
    if (CGRectIsInfinite(part)) return whole;
    part = CGRectIntersection(CGRectIntegral(CGRectOffset(part, point.x - from.origin.x, point.y - from.origin.y)), whole);
    return CGRectIsEmpty(part) ? CGRectZero : part;
}

- (CIRenderTask *)startTaskToRender:(CIImage *)image fromRect:(CGRect)fromRect toDestination:(CIRenderDestination *)destination atPoint:(CGPoint)atPoint error:(NSError **)error {
    CIFXDestination *state = destination.cifx;
    CGRect area = Area(state, image, fromRect, atPoint);
    CFAbsoluteTime start = CFAbsoluteTimeGetCurrent();
    BOOL done = WithMemory(state, ^(char *base, size_t rowBytes) {
        if (CGRectIsEmpty(area)) return;
        CGColorSpaceRef space = destination.colorSpace;
        CIFXNode *node = image.cifxNode;
        BOOL linear = self.cifxLinear;
        if (!CGRectIsInfinite(fromRect)) node = [node transformed:CGAffineTransformMakeTranslation(atPoint.x - fromRect.origin.x, atPoint.y - fromRect.origin.y)];
        CGAffineTransform flip = CGAffineTransformMake(1, 0, 0, -1, 0, state.height);
        if (state.kernel) {
            CIFXNode *under = [CIFXNode bitmap:base length:rowBytes * state.height rowBytes:rowBytes width:state.width height:state.height format:state.format colorSpace:space];
            if (!state.flipped) under = [under transformed:flip];
            node = [state.kernel applyWithForeground:[CIImage cifxImage:node] background:[CIImage cifxImage:under]].cifxNode;
            if (state.blendsInDestination) linear = NO;
        }
        CGRect part = area;
        if (!state.flipped) {
            node = [node transformed:flip];
            part.origin.y = state.height - CGRectGetMaxY(area);
        }
        char *first = base + (size_t)(state.height - CGRectGetMaxY(part)) * rowBytes + (size_t)part.origin.x * [CIFXNode bytesPerPixel:state.format];
        [node render:first rowBytes:rowBytes x:part.origin.x y:part.origin.y width:part.size.width height:part.size.height format:state.format colorSpace:space
              linear:linear alphaMode:state.alphaMode];
    });
    if (done) return Task(CFAbsoluteTimeGetCurrent() - start, area);
    CIFXFail(error, 1, @"The destination can't be written to.");
    return nil;
}

- (CIRenderTask *)startTaskToRender:(CIImage *)image toDestination:(CIRenderDestination *)destination error:(NSError **)error {
    CGRect whole = CGRectMake(0, 0, destination.width, destination.height);
    return [self startTaskToRender:image fromRect:whole toDestination:destination atPoint:CGPointZero error:error];
}

- (BOOL)prepareRender:(CIImage *)image fromRect:(CGRect)fromRect toDestination:(CIRenderDestination *)destination atPoint:(CGPoint)atPoint error:(NSError **)error {
    return destination.cifx.format ? YES : CIFXFail(error, 1, @"The destination can't be written to.");
}

- (CIRenderTask *)estimateRender:(CIImage *)image fromRect:(CGRect)fromRect toDestination:(CIRenderDestination *)destination atPoint:(CGPoint)atPoint error:(NSError **)error {
    return [self prepareRender:image fromRect:fromRect toDestination:destination atPoint:atPoint error:error] ? Task(0, Area(destination.cifx, image, fromRect, atPoint)) : nil;
}

- (CIRenderTask *)startTaskToClear:(CIRenderDestination *)destination error:(NSError **)error {
    CIFXDestination *state = destination.cifx;
    size_t length = state.width * [CIFXNode bytesPerPixel:state.format];
    BOOL done = WithMemory(state, ^(char *base, size_t rowBytes) {
        for (NSUInteger row = 0; row < state.height; row++) memset(base + row * rowBytes, 0, length);
    });
    if (done) return Task(0, CGRectMake(0, 0, state.width, state.height));
    CIFXFail(error, 1, @"The destination can't be written to.");
    return nil;
}

@end
