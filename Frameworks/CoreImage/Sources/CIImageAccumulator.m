// Accumulators: pixels that a program adds to, step by step.
#import "Internal.h"

/// The pixels, as float RGBA in extended sRGB with the top row first.
HIDDEN @interface CIFXAccumulated : NSObject
@property CGRect extent;
@property CIFormat format;
@property NSMutableData *pixels;
@end

@implementation CIFXAccumulated
@end

@implementation CIImageAccumulator

static CIFXAccumulated *State(CIImageAccumulator *accumulator) { return (__bridge CIFXAccumulated *)accumulator->_state; }

+ (instancetype)imageAccumulatorWithExtent:(CGRect)extent format:(CIFormat)format { return [[self alloc] initWithExtent:extent format:format]; }
+ (instancetype)imageAccumulatorWithExtent:(CGRect)extent format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace { return [[self alloc] initWithExtent:extent format:format]; }
- (instancetype)initWithExtent:(CGRect)extent format:(CIFormat)format colorSpace:(CGColorSpaceRef)colorSpace { return [self initWithExtent:extent format:format]; }

- (instancetype)initWithExtent:(CGRect)extent format:(CIFormat)format {
    if (CGRectIsEmpty(extent) || CGRectIsInfinite(extent) || ![CIFXNode bytesPerPixel:format]) return nil;
    if ((self = [super init])) {
        CIFXAccumulated *state = [CIFXAccumulated new];
        state.extent = CGRectIntegral(extent);
        state.format = format;
        _state = (void *)CFBridgingRetain(state);
        [self clear];
    }
    return self;
}

- (void)dealloc { if (_state) CFRelease(_state); }
- (CGRect)extent { return State(self).extent; }
- (CIFormat)format { return State(self).format; }
- (CIImage *)image { return [CIImage cifxImage:CIFXNodeOfPixels(State(self).pixels, self.extent)]; }
- (void)setImage:(CIImage *)image { [self setImage:image dirtyRect:self.extent]; }

- (void)setImage:(CIImage *)image dirtyRect:(CGRect)dirtyRect {
    CGRect extent = self.extent, dirty = CGRectIntersection(CIFXWhole(dirtyRect), extent);
    if (!image || CGRectIsEmpty(dirty)) return;
    // The image may be made from this accumulator's own, so its pixels are finished before any is replaced.
    NSData *pixels = CIFXPixels(image.cifxNode, dirty);
    size_t width = extent.size.width, count = dirty.size.width, left = dirty.origin.x - extent.origin.x, top = CGRectGetMaxY(extent) - CGRectGetMaxY(dirty);
    char *to = State(self).pixels.mutableBytes;
    for (size_t row = 0; row < dirty.size.height; row++)
        memcpy(to + ((top + row) * width + left) * 16, (const char *)pixels.bytes + row * count * 16, count * 16);
}

- (void)clear { State(self).pixels = [NSMutableData dataWithLength:self.extent.size.width * self.extent.size.height * 16]; }

@end
