// Variable rasterization rates: how much of each part of the screen is drawn, for each layer.
#import "Internal.h"

@interface MTLRasterizationRateSampleArray ()
@property (nonatomic, nonnull) NSMutableData *_rates;
@end

@implementation MTLRasterizationRateSampleArray
@synthesize _rates = _rates;
- (NSNumber *)objectAtIndexedSubscript:(NSUInteger)index {
    MTLCheckIndex(self, _cmd, index, _rates.length / sizeof(float));
    return @(((const float *)_rates.bytes)[index]);
}
- (void)setObject:(NSNumber *)value atIndexedSubscript:(NSUInteger)index {
    MTLCheckIndex(self, _cmd, index, _rates.length / sizeof(float));
    ((float *)_rates.mutableBytes)[index] = value.floatValue;
}
@end

static MTLRasterizationRateSampleArray *Rates(const float *rates, NSUInteger count) {
    MTLRasterizationRateSampleArray *array = [MTLRasterizationRateSampleArray new];
    array._rates = rates ? [NSMutableData dataWithBytes:rates length:count * sizeof(float)] : [NSMutableData dataWithLength:count * sizeof(float)];
    return array;
}

@implementation MTLRasterizationRateLayerDescriptor
- (instancetype)init { return nil; }
- (instancetype)initWithSampleCount:(MTLSize)sampleCount {
    if (!(self = [super init])) return nil;
    _sampleCount = _maxSampleCount = sampleCount;
    _horizontal = Rates(NULL, sampleCount.width);
    _vertical = Rates(NULL, sampleCount.height);
    return self;
}
- (instancetype)initWithSampleCount:(MTLSize)sampleCount horizontal:(const float *)horizontal vertical:(const float *)vertical {
    if (!(self = [self initWithSampleCount:sampleCount])) return nil;
    _horizontal = Rates(horizontal, sampleCount.width);
    _vertical = Rates(vertical, sampleCount.height);
    return self;
}
- (float *)horizontalSampleStorage { return _horizontal._rates.mutableBytes; }
- (float *)verticalSampleStorage { return _vertical._rates.mutableBytes; }
- (id)copyWithZone:(NSZone *)zone {
    MTLRasterizationRateLayerDescriptor *copy = [[MTLRasterizationRateLayerDescriptor alloc] initWithSampleCount:_maxSampleCount horizontal:self.horizontalSampleStorage vertical:self.verticalSampleStorage];
    copy.sampleCount = _sampleCount;
    return copy;
}
- (BOOL)isEqual:(MTLRasterizationRateLayerDescriptor *)other {
    if (![other isKindOfClass:MTLRasterizationRateLayerDescriptor.class]) return NO;
    MTLSize size = other.sampleCount;
    return !memcmp(&_sampleCount, &size, sizeof size) && [_horizontal._rates isEqual:other.horizontal._rates] && [_vertical._rates isEqual:other.vertical._rates];
}
- (NSUInteger)hash { return _sampleCount.width * 31 + _sampleCount.height; }
@end

/// A map's layers.
@interface MTLRasterizationRateLayerArray ()
@property (nonatomic, nonnull) NSMutableDictionary<NSNumber *, MTLRasterizationRateLayerDescriptor *> *_layers;
@end

@implementation MTLRasterizationRateLayerArray
@synthesize _layers = _layers;
- (instancetype)init {
    if ((self = [super init])) _layers = [NSMutableDictionary dictionary];
    return self;
}
- (MTLRasterizationRateLayerDescriptor *)objectAtIndexedSubscript:(NSUInteger)layerIndex { return _layers[@(layerIndex)]; }
- (void)setObject:(MTLRasterizationRateLayerDescriptor *)layer atIndexedSubscript:(NSUInteger)layerIndex { _layers[@(layerIndex)] = layer; }
@end

@implementation MTLRasterizationRateMapDescriptor
+ (MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize {
    MTLRasterizationRateMapDescriptor *map = [self new];
    map.screenSize = screenSize;
    return map;
}
+ (MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize layer:(MTLRasterizationRateLayerDescriptor *)layer {
    return [self rasterizationRateMapDescriptorWithScreenSize:screenSize layerCount:1 layers:&layer];
}
+ (MTLRasterizationRateMapDescriptor *)rasterizationRateMapDescriptorWithScreenSize:(MTLSize)screenSize layerCount:(NSUInteger)layerCount layers:(MTLRasterizationRateLayerDescriptor *const *)layers {
    MTLRasterizationRateMapDescriptor *map = [self rasterizationRateMapDescriptorWithScreenSize:screenSize];
    for (NSUInteger index = 0; index < layerCount; index++) map.layers[index] = layers[index];
    return map;
}
- (instancetype)init {
    if ((self = [super init])) _layers = [MTLRasterizationRateLayerArray new];
    return self;
}
- (MTLRasterizationRateLayerDescriptor *)layerAtIndex:(NSUInteger)layerIndex { return _layers[layerIndex]; }
- (void)setLayer:(MTLRasterizationRateLayerDescriptor *)layer atIndex:(NSUInteger)layerIndex { _layers[layerIndex] = layer; }
// QUIRK: only the layers up to the first place without one count, though those after it are kept (seen on macOS 27.0, pinned by the
// test "layers after a gap").
- (NSUInteger)layerCount {
    NSUInteger count = 0;
    while (_layers[count]) count++;
    return count;
}
- (id)copyWithZone:(NSZone *)zone {
    MTLRasterizationRateMapDescriptor *copy = [[self class] rasterizationRateMapDescriptorWithScreenSize:_screenSize];
    copy.label = _label;
    [_layers._layers enumerateKeysAndObjectsUsingBlock:^(NSNumber *index, MTLRasterizationRateLayerDescriptor *layer, BOOL *stop) {
        copy.layers._layers[index] = [layer copy];
    }];
    return copy;
}
- (BOOL)isEqual:(MTLRasterizationRateMapDescriptor *)other {
    if (![other isKindOfClass:MTLRasterizationRateMapDescriptor.class]) return NO;
    MTLSize size = other.screenSize;
    return !memcmp(&_screenSize, &size, sizeof size) && [_layers._layers isEqual:other.layers._layers];
}
- (NSUInteger)hash { return _screenSize.width * 31 + _screenSize.height; }
@end
