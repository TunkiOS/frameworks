// Processors: a program's own code that makes an image's pixels from those of others.
#import "Internal.h"
#import <IOSurface/IOSurfaceObjC.h>

/// Pixels in a surface, for a processor to read or write. The top row is first.
HIDDEN @interface CIFXBlock : NSObject <CIImageProcessorInput, CIImageProcessorOutput>
@property (readonly, nonatomic) CGRect region;
@property (readonly, nonatomic) CIFormat format;
- (instancetype)initWithRegion:(CGRect)region format:(CIFormat)format;
- (CIFXNode *)node;
@end

#pragma clang diagnostic ignored "-Wmismatched-return-types"

@implementation CIFXBlock {
    IOSurface *_surface;
    CVPixelBufferRef _buffer;
    NSMutableDictionary *_temporary;
}

- (instancetype)initWithRegion:(CGRect)region format:(CIFormat)format {
    if ((self = [super init])) {
        size_t pixel = [CIFXNode bytesPerPixel:format], width = region.size.width, height = region.size.height, rowBytes = (width * pixel + 63) / 64 * 64;
        // The surface's own name for the format, where it has one.
        OSType type = 0;
        for (OSType known = 0, i = 0; i < 10; i++) {
            known = (OSType[]){ kCVPixelFormatType_32BGRA, kCVPixelFormatType_32RGBA, kCVPixelFormatType_32ARGB, kCVPixelFormatType_32ABGR, kCVPixelFormatType_64RGBAHalf,
                                kCVPixelFormatType_128RGBAFloat, kCVPixelFormatType_OneComponent8, kCVPixelFormatType_OneComponent16, kCVPixelFormatType_OneComponent16Half,
                                kCVPixelFormatType_OneComponent32Float }[i];
            if (CIFXFormatOfPixels(known) == format) type = known;
        }
        _surface = [[IOSurface alloc] initWithProperties:@{ IOSurfacePropertyKeyWidth: @(width), IOSurfacePropertyKeyHeight: @(height), IOSurfacePropertyKeyPixelFormat: @(type),
                                                            IOSurfacePropertyKeyBytesPerElement: @(pixel), IOSurfacePropertyKeyBytesPerRow: @(rowBytes) }];
        if (!pixel || !_surface) return nil;
        _region = region;
        _format = format;
        _temporary = [NSMutableDictionary dictionary];
    }
    return self;
}

- (void)dealloc { CVPixelBufferRelease(_buffer); }
- (size_t)bytesPerRow { return _surface.bytesPerRow; }
- (void *)baseAddress { return _surface.baseAddress; }
- (IOSurfaceRef)surface { return (__bridge IOSurfaceRef)_surface; }

- (CVPixelBufferRef)pixelBuffer {
    if (!_buffer) CVPixelBufferCreateWithIOSurface(NULL, self.surface, NULL, &_buffer);
    return _buffer;
}

// The work is on the processor, so there is no texture and no command buffer.
- (id<MTLTexture>)metalTexture { return nil; }
- (id<MTLCommandBuffer>)metalCommandBuffer { return nil; }
/// The same for pixels of the same place and format.
- (uint64_t)digest { return [NSStringFromRect(_region) stringByAppendingFormat:@"%d", _format].hash; }
- (NSUInteger)roiTileIndex { return 0; }
- (NSUInteger)roiTileCount { return 1; }

- (IOSurface *)temporarySurfaceWithIdentifier:(NSString *)identifier format:(OSType)format width:(size_t)width height:(size_t)height {
    NSArray *key = @[@"surface", identifier, @(format), @(width), @(height)];
    size_t pixel = [CIFXNode bytesPerPixel:CIFXFormatOfPixels(format)];
    if (!_temporary[key] && pixel)
        _temporary[key] = [[IOSurface alloc] initWithProperties:@{ IOSurfacePropertyKeyWidth: @(width), IOSurfacePropertyKeyHeight: @(height), IOSurfacePropertyKeyPixelFormat: @(format),
                                                                   IOSurfacePropertyKeyBytesPerElement: @(pixel) }];
    return _temporary[key];
}

- (CVPixelBufferRef)temporaryPixelBufferWithIdentifier:(NSString *)identifier format:(OSType)format width:(size_t)width height:(size_t)height attributes:(NSDictionary *)attributes {
    NSArray *key = @[@"buffer", identifier, @(format), @(width), @(height)];
    if (!_temporary[key]) {
        CVPixelBufferRef buffer = NULL;
        CVPixelBufferCreate(NULL, width, height, format, (__bridge CFDictionaryRef)attributes, &buffer);
        if (buffer) _temporary[key] = CFBridgingRelease(buffer);
    }
    return (__bridge CVPixelBufferRef)_temporary[key];
}

- (CIFXNode *)node {
    CIFXNode *node = [CIFXNode bitmap:_surface.baseAddress length:_surface.bytesPerRow * _surface.height rowBytes:_surface.bytesPerRow width:_surface.width height:_surface.height
                               format:_format colorSpace:NULL];
    return [node transformed:CGAffineTransformMakeTranslation(_region.origin.x, _region.origin.y)];
}

@end

@implementation CIImageProcessorKernel

+ (BOOL)processWithInputs:(NSArray<id<CIImageProcessorInput>> *)inputs arguments:(NSDictionary<NSString *, id> *)arguments output:(id<CIImageProcessorOutput>)output error:(NSError **)error {
    return CIFXFail(error, 1, @"The class doesn't process its inputs.");
}

+ (BOOL)processWithInputs:(NSArray<id<CIImageProcessorInput>> *)inputs arguments:(NSDictionary<NSString *, id> *)arguments outputs:(NSArray<id<CIImageProcessorOutput>> *)outputs error:(NSError **)error {
    return outputs.count == 1 ? [self processWithInputs:inputs arguments:arguments output:outputs[0] error:error] : CIFXFail(error, 1, @"The class doesn't make several outputs.");
}

+ (CGRect)roiForInput:(int)inputIndex arguments:(NSDictionary<NSString *, id> *)arguments outputRect:(CGRect)outputRect { return outputRect; }

+ (NSArray<CIVector *> *)roiTileArrayForInput:(int)inputIndex arguments:(NSDictionary<NSString *, id> *)arguments outputRect:(CGRect)outputRect {
    return @[[CIVector vectorWithCGRect:[self roiForInput:inputIndex arguments:arguments outputRect:outputRect]]];
}

// 0 stands for the format that contexts work in.
+ (CIFormat)formatForInputAtIndex:(int)inputIndex { return 0; }
+ (CIFormat)outputFormat { return 0; }
+ (CIFormat)outputFormatAtIndex:(int)outputIndex arguments:(NSDictionary<NSString *, id> *)arguments { return self.outputFormat; }
+ (bool)outputIsOpaque { return false; }
+ (bool)synchronizeInputs { return true; }

/// Runs the processor for some outputs at once; nil, or a node for each output.
static NSArray<CIFXNode *> *Run(Class kernel, NSArray<CIVector *> *rects, NSArray<CIImage *> *inputs, NSDictionary *arguments, BOOL linear, BOOL several) {
    NSMutableArray *read = [NSMutableArray array], *written = [NSMutableArray array], *nodes = [NSMutableArray array];
    for (NSUInteger i = 0; i < inputs.count; i++) {
        CGRect rect = CGRectNull;
        for (CIVector *output in rects) rect = CGRectUnion(rect, [kernel roiForInput:(int)i arguments:arguments outputRect:output.CGRectValue]);
        rect = CGRectIsInfinite(rect) ? inputs[i].extent : CGRectIntegral(rect);
        if (CGRectIsEmpty(rect) || CGRectIsInfinite(rect)) return nil;
        CIFXBlock *pixels = [[CIFXBlock alloc] initWithRegion:rect format:[kernel formatForInputAtIndex:(int)i] ?: kCIFormatRGBAh];
        if (!pixels) return nil;
        [inputs[i].cifxNode render:(void *)pixels.baseAddress rowBytes:pixels.bytesPerRow x:rect.origin.x y:rect.origin.y width:rect.size.width height:rect.size.height
                            format:pixels.format colorSpace:NULL linear:linear alphaMode:CIRenderDestinationAlphaPremultiplied];
        [read addObject:pixels];
    }
    for (NSUInteger i = 0; i < rects.count; i++) {
        CIFormat format = several ? [kernel outputFormatAtIndex:(int)i arguments:arguments] : [kernel outputFormat];
        CIFXBlock *pixels = [[CIFXBlock alloc] initWithRegion:rects[i].CGRectValue format:format ?: kCIFormatRGBAh];
        if (!pixels) return nil;
        [written addObject:pixels];
    }
    NSError *error;
    BOOL done = several ? [kernel processWithInputs:read arguments:arguments outputs:written error:&error] : [kernel processWithInputs:read arguments:arguments output:written[0] error:&error];
    if (!done) {
        NSLog(@"[CIImageProcessorKernel] %@ failed: %@", kernel, error);
        return nil;
    }
    for (CIFXBlock *pixels in written) [nodes addObject:pixels.node];
    return nodes;
}

/// Images that the processor makes when one of them is first rendered, once for each working space. One it fails to make is clear.
static NSArray<CIImage *> *Images(Class kernel, NSArray<CIVector *> *extents, NSArray<CIImage *> *inputs, NSDictionary *arguments, BOOL several, NSError **error) {
    NSMutableArray<CIVector *> *rects = [NSMutableArray array];
    for (CIVector *extent in extents) {
        CGRect rect = extent.CGRectValue;
        if (CGRectIsEmpty(rect) || CGRectIsInfinite(rect)) { CIFXFail(error, 1, @"The extent of an output must have edges."); return nil; }
        [rects addObject:[CIVector vectorWithCGRect:CGRectIntegral(rect)]];
    }
    NSMutableDictionary<NSNumber *, NSArray *> *made = [NSMutableDictionary dictionary];
    NSMutableArray *images = [NSMutableArray array];
    for (NSUInteger i = 0; i < rects.count; i++) {
        CIFXNode *node = [CIFXNode extent:rects[i].CGRectValue rendering:^(void *bytes, NSInteger rowBytes, NSInteger x, NSInteger y, NSInteger width, NSInteger height, BOOL linear) {
            NSArray<CIFXNode *> *nodes;
            @synchronized (made) { nodes = made[@(linear)] ?: (made[@(linear)] = Run(kernel, rects, inputs, arguments, linear, several) ?: @[]); }
            if (nodes.count) [nodes[i] render:bytes rowBytes:rowBytes x:x y:y width:width height:height format:kCIFormatRGBAf colorSpace:NULL linear:linear alphaMode:CIRenderDestinationAlphaPremultiplied];
        }];
        [images addObject:[CIImage cifxImage:node]];
    }
    return images;
}

+ (CIImage *)applyWithExtent:(CGRect)extent inputs:(NSArray<CIImage *> *)inputs arguments:(NSDictionary<NSString *, id> *)arguments error:(NSError **)error {
    CIImage *image = Images(self, @[[CIVector vectorWithCGRect:extent]], inputs, arguments, NO, error).firstObject;
    image.cifx.opaque = self.outputIsOpaque;
    return image;
}

+ (NSArray<CIImage *> *)applyWithExtents:(NSArray<CIVector *> *)extents inputs:(NSArray<CIImage *> *)inputs arguments:(NSDictionary<NSString *, id> *)arguments error:(NSError **)error {
    return Images(self, extents, inputs, arguments, YES, error);
}

+ (CIImage *)applyWithTiledExtent:(NSArray<CIVector *> *)tileExtents inputs:(NSArray<CIImage *> *)inputs arguments:(NSDictionary<NSString *, id> *)args error:(NSError **)error {
    // Each tile is a run of its own.
    CIImage *whole;
    for (CIVector *tile in tileExtents) {
        CIImage *image = [self applyWithExtent:tile.CGRectValue inputs:inputs arguments:args error:error];
        if (!image) return nil;
        whole = whole ? [image imageByCompositingOverImage:whole] : image;
    }
    return whole;
}

@end
