// Kernels and samplers. Programs in the kernel languages can't be built here; the built-in blend kernels work.
#import "Internal.h"

@implementation CIKernel

- (void)dealloc { if (_priv) CFRelease(_priv); }

+ (NSArray<CIKernel *> *)kernelsWithString:(NSString *)string { return nil; }
+ (instancetype)kernelWithString:(NSString *)string { return nil; }

+ (NSArray<CIKernel *> *)kernelsWithMetalString:(NSString *)source error:(NSError **)error {
    CIFXFail(error, 13, @"There is no compiler for Metal's language.");
    return nil;
}

+ (instancetype)kernelWithFunctionName:(NSString *)name fromMetalLibraryData:(NSData *)data error:(NSError **)error {
    CIFXFail(error, 6, @"Kernels of a Metal library can't be run.");
    return nil;
}

+ (instancetype)kernelWithFunctionName:(NSString *)name fromMetalLibraryData:(NSData *)data outputPixelFormat:(CIFormat)format error:(NSError **)error {
    return [self kernelWithFunctionName:name fromMetalLibraryData:data error:error];
}

+ (NSArray<NSString *> *)kernelNamesFromMetalLibraryData:(NSData *)data { return @[]; }
- (NSString *)name { return _priv ? [CIFXNode kernelName:(__bridge NSString *)_priv] : @""; }
- (void)setROISelector:(SEL)method {}
- (CIImage *)applyWithExtent:(CGRect)extent roiCallback:(CIKernelROICallback)callback arguments:(NSArray<id> *)args { return nil; }

@end

BOOL CIFXFail(NSError **error, NSInteger code, NSString *text) {
    if (error) *error = [NSError errorWithDomain:@"CIKernel" code:code userInfo:@{ NSLocalizedDescriptionKey: text }];
    return NO;
}

@implementation CIColorKernel
+ (instancetype)kernelWithString:(NSString *)string { return nil; }
- (CIImage *)applyWithExtent:(CGRect)extent arguments:(NSArray<id> *)args { return nil; }
@end

@implementation CIWarpKernel
+ (instancetype)kernelWithString:(NSString *)string { return nil; }
- (CIImage *)applyWithExtent:(CGRect)extent roiCallback:(CIKernelROICallback)callback inputImage:(CIImage *)image arguments:(NSArray<id> *)args { return nil; }
@end

@implementation CIBlendKernel

+ (instancetype)kernelWithString:(NSString *)string { return nil; }

/// The one kernel of a name, which is the name of the class's property for it.
static CIBlendKernel *Kernel(NSString *name) {
    static NSMutableDictionary<NSString *, CIBlendKernel *> *kernels;
    @synchronized (CIBlendKernel.class) {
        if (!kernels) kernels = [NSMutableDictionary dictionary];
        CIBlendKernel *kernel = kernels[name];
        if (!kernel) {
            kernel = kernels[name] = [CIBlendKernel new];
            kernel->_priv = (void *)CFBridgingRetain(name);
        }
        return kernel;
    }
}

- (CIImage *)applyWithForeground:(CIImage *)foreground background:(CIImage *)background {
    if (!_priv || !foreground || !background) return nil;
    return [CIImage cifxImage:[foreground.cifxNode blended:(__bridge NSString *)_priv onto:background.cifxNode]];
}

- (CIImage *)applyWithForeground:(CIImage *)foreground background:(CIImage *)background colorSpace:(CGColorSpaceRef)colorSpace {
    // Both go to the color space, and what they make comes back.
    CIImage *blended = [self applyWithForeground:[foreground imageByColorMatchingWorkingSpaceToColorSpace:colorSpace]
                                      background:[background imageByColorMatchingWorkingSpaceToColorSpace:colorSpace]];
    return [blended imageByColorMatchingColorSpaceToWorkingSpace:colorSpace];
}

- (CIImage *)applyWithExtent:(CGRect)extent arguments:(NSArray<id> *)args {
    if (args.count != 2 || ![args[0] isKindOfClass:CIImage.class] || ![args[1] isKindOfClass:CIImage.class]) return nil;
    return [[self applyWithForeground:args[0] background:args[1]] imageByCroppingToRect:extent];
}

#define KERNEL(name) + (CIBlendKernel *)name { return Kernel(@#name); }
KERNEL(componentAdd)
KERNEL(componentMultiply)
KERNEL(componentMin)
KERNEL(componentMax)
KERNEL(clear)
KERNEL(source)
KERNEL(destination)
KERNEL(sourceOver)
KERNEL(destinationOver)
KERNEL(sourceIn)
KERNEL(destinationIn)
KERNEL(sourceOut)
KERNEL(destinationOut)
KERNEL(sourceAtop)
KERNEL(destinationAtop)
KERNEL(exclusiveOr)
KERNEL(multiply)
KERNEL(screen)
KERNEL(overlay)
KERNEL(darken)
KERNEL(lighten)
KERNEL(colorDodge)
KERNEL(colorBurn)
KERNEL(hardLight)
KERNEL(softLight)
KERNEL(difference)
KERNEL(exclusion)
KERNEL(hue)
KERNEL(saturation)
KERNEL(color)
KERNEL(luminosity)
KERNEL(subtract)
KERNEL(divide)
KERNEL(linearBurn)
KERNEL(linearDodge)
KERNEL(vividLight)
KERNEL(linearLight)
KERNEL(pinLight)
KERNEL(hardMix)
KERNEL(darkerColor)
KERNEL(lighterColor)

@end

@implementation CISampler

+ (instancetype)samplerWithImage:(CIImage *)im { return [[self alloc] initWithImage:im options:nil]; }
+ (instancetype)samplerWithImage:(CIImage *)im options:(NSDictionary *)dict { return [[self alloc] initWithImage:im options:dict]; }

/// Keys and values up to nil.
#define PAIRS(list, key0) ({ \
    NSMutableDictionary *pairs = [NSMutableDictionary dictionary]; \
    va_start(list, key0); \
    for (id key = key0; key; key = va_arg(list, id)) { id value = va_arg(list, id); if (value) pairs[key] = value; } \
    va_end(list); \
    pairs; })

+ (instancetype)samplerWithImage:(CIImage *)im keysAndValues:(id)key0, ... {
    va_list list;
    return [[self alloc] initWithImage:im options:PAIRS(list, key0)];
}

- (instancetype)initWithImage:(CIImage *)im keysAndValues:(id)key0, ... {
    va_list list;
    return [self initWithImage:im options:PAIRS(list, key0)];
}

- (instancetype)initWithImage:(CIImage *)im { return [self initWithImage:im options:nil]; }

- (instancetype)initWithImage:(CIImage *)im options:(NSDictionary *)dict {
    if (!im) return nil;
    if ((self = [super init])) {
        CIFXNode *node = im.cifxNode;
        if ([dict[kCISamplerFilterMode] isEqual:kCISamplerFilterNearest]) node = [node sampledNearest:YES];
        id matrix = dict[kCISamplerAffineMatrix];
        if ([matrix isKindOfClass:NSArray.class] && [matrix count] == 6) {
            CGAffineTransform t = CGAffineTransformMake([matrix[0] doubleValue], [matrix[1] doubleValue], [matrix[2] doubleValue], [matrix[3] doubleValue],
                                                        [matrix[4] doubleValue], [matrix[5] doubleValue]);
            node = [node transformed:t];
        } else if ([matrix isKindOfClass:NSAffineTransform.class]) {
            NSAffineTransformStruct t = [matrix transformStruct];
            node = [node transformed:CGAffineTransformMake(t.m11, t.m12, t.m21, t.m22, t.tX, t.tY)];
        }
        if ([dict[kCISamplerWrapMode] isEqual:kCISamplerWrapClamp]) node = [node clamped];
        _priv = (void *)CFBridgingRetain([CIImage cifxImage:node]);
    }
    return self;
}

- (void)dealloc { if (_priv) CFRelease(_priv); }
/// The image as the options change it, for a filter that is given the sampler.
- (CIImage *)cifxImage { return (__bridge CIImage *)_priv; }
- (CIFilterShape *)definition { return [CIFilterShape shapeWithRect:self.extent]; }
- (CGRect)extent { return self.cifxImage.extent; }
- (id)copyWithZone:(NSZone *)zone { return self; }

@end
