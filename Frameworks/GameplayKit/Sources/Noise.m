#import "Internal.h"

#pragma mark Sources

@implementation GKNoiseSource
- (id)_noise { return GKNoiseConstant(0); }
@end

@implementation GKCoherentNoiseSource
/// Sets what all kinds have.
static id Set(GKCoherentNoiseSource *source, double frequency, NSInteger octaveCount, double lacunarity, int32_t seed) {
    source.frequency = frequency;
    source.octaveCount = octaveCount;
    source.lacunarity = lacunarity;
    source.seed = seed;
    return source;
}
@end

@implementation GKPerlinNoiseSource
+ (instancetype)perlinNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)count persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed {
    return [[self alloc] initWithFrequency:frequency octaveCount:count persistence:persistence lacunarity:lacunarity seed:seed];
}
- (instancetype)init { return [self initWithFrequency:1 octaveCount:6 persistence:0.5 lacunarity:2 seed:0]; }
- (instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)count persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed {
    if ((self = Set([super init], frequency, count, lacunarity, seed))) _persistence = persistence;
    return self;
}
- (id)_noise { return GKNoiseCoherent(0, self.frequency, self.octaveCount, _persistence, self.lacunarity, self.seed); }
@end

@implementation GKBillowNoiseSource
+ (instancetype)billowNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)count persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed {
    return [[self alloc] initWithFrequency:frequency octaveCount:count persistence:persistence lacunarity:lacunarity seed:seed];
}
- (instancetype)init { return [self initWithFrequency:1 octaveCount:6 persistence:0.5 lacunarity:2 seed:0]; }
- (instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)count persistence:(double)persistence lacunarity:(double)lacunarity seed:(int32_t)seed {
    if ((self = Set([super init], frequency, count, lacunarity, seed))) _persistence = persistence;
    return self;
}
- (id)_noise { return GKNoiseCoherent(1, self.frequency, self.octaveCount, _persistence, self.lacunarity, self.seed); }
@end

@implementation GKRidgedNoiseSource
+ (instancetype)ridgedNoiseSourceWithFrequency:(double)frequency octaveCount:(NSInteger)count lacunarity:(double)lacunarity seed:(int32_t)seed {
    return [[self alloc] initWithFrequency:frequency octaveCount:count lacunarity:lacunarity seed:seed];
}
- (instancetype)init { return [self initWithFrequency:1 octaveCount:6 lacunarity:2 seed:0]; }
- (instancetype)initWithFrequency:(double)frequency octaveCount:(NSInteger)count lacunarity:(double)lacunarity seed:(int32_t)seed {
    return Set([super init], frequency, count, lacunarity, seed);
}
- (id)_noise { return GKNoiseCoherent(2, self.frequency, self.octaveCount, 0, self.lacunarity, self.seed); }
@end

@implementation GKVoronoiNoiseSource
+ (instancetype)voronoiNoiseWithFrequency:(double)frequency displacement:(double)displacement distanceEnabled:(BOOL)distance seed:(int32_t)seed {
    return [[self alloc] initWithFrequency:frequency displacement:displacement distanceEnabled:distance seed:seed];
}
- (instancetype)init { return [self initWithFrequency:1 displacement:1 distanceEnabled:NO seed:0]; }
- (instancetype)initWithFrequency:(double)frequency displacement:(double)displacement distanceEnabled:(BOOL)distance seed:(int32_t)seed {
    if ((self = [super init])) {
        _frequency = frequency;
        _displacement = displacement;
        _distanceEnabled = distance;
        _seed = seed;
    }
    return self;
}
- (id)_noise { return GKNoiseVoronoi(_frequency, _displacement, _distanceEnabled, _seed); }
@end

@implementation GKConstantNoiseSource
+ (instancetype)constantNoiseWithValue:(double)value { return [[self alloc] initWithValue:value]; }
- (instancetype)init { return [self initWithValue:0]; }
- (instancetype)initWithValue:(double)value {
    if ((self = [super init])) _value = value;
    return self;
}
- (id)_noise { return GKNoiseConstant(_value); }
@end

@implementation GKCylindersNoiseSource
+ (instancetype)cylindersNoiseWithFrequency:(double)frequency { return [[self alloc] initWithFrequency:frequency]; }
- (instancetype)init { return [self initWithFrequency:1]; }
- (instancetype)initWithFrequency:(double)frequency {
    if ((self = [super init])) _frequency = frequency;
    return self;
}
- (id)_noise { return GKNoiseCylinders(_frequency); }
@end

@implementation GKSpheresNoiseSource
+ (instancetype)spheresNoiseWithFrequency:(double)frequency { return [[self alloc] initWithFrequency:frequency]; }
- (instancetype)init { return [self initWithFrequency:1]; }
- (instancetype)initWithFrequency:(double)frequency {
    if ((self = [super init])) _frequency = frequency;
    return self;
}
- (id)_noise { return GKNoiseSpheres(_frequency); }
@end

@implementation GKCheckerboardNoiseSource
+ (instancetype)checkerboardNoiseWithSquareSize:(double)size { return [[self alloc] initWithSquareSize:size]; }
- (instancetype)init { return [self initWithSquareSize:1]; }
- (instancetype)initWithSquareSize:(double)size {
    if ((self = [super init])) _squareSize = size;
    return self;
}
- (id)_noise { return GKNoiseCheckerboard(_squareSize); }
@end

#pragma mark Noise

/// The numbers of an array, for a call. The data lives as long as the caller's pool.
static const double *Doubles(NSArray<NSNumber *> *numbers) {
    NSMutableData *data = [NSMutableData dataWithLength:(numbers.count + 1) * sizeof(double)];
    double *values = data.mutableBytes;
    for (NSNumber *number in numbers) *values++ = number.doubleValue;
    return CFAutorelease(CFBridgingRetain(data)), data.bytes;
}

/// Black, white, or between.
static SKColor *Gray(CGFloat white) {
#if TARGET_OS_OSX
    return [SKColor colorWithSRGBRed:white green:white blue:white alpha:1];
#else
    return [SKColor colorWithRed:white green:white blue:white alpha:1];
#endif
}

@implementation GKNoise {
    id _value;
}

+ (instancetype)noiseWithNoiseSource:(GKNoiseSource *)source { return [[self alloc] initWithNoiseSource:source]; }
+ (instancetype)noiseWithNoiseSource:(GKNoiseSource *)source gradientColors:(NSDictionary<NSNumber *, SKColor *> *)colors {
    return [[self alloc] initWithNoiseSource:source gradientColors:colors];
}
+ (instancetype)noiseWithComponentNoises:(NSArray<GKNoise *> *)noises selectionNoise:(GKNoise *)selection {
    // Each gets as much of the range from -1 to 1.
    NSMutableArray *boundaries = [NSMutableArray new], *distances = [NSMutableArray new];
    for (NSUInteger index = 1; index < noises.count; index++) {
        [boundaries addObject:@(-1 + 2.0 * index / noises.count)];
        [distances addObject:@0];
    }
    return [self noiseWithComponentNoises:noises selectionNoise:selection componentBoundaries:boundaries boundaryBlendDistances:distances];
}
+ (instancetype)noiseWithComponentNoises:(NSArray<GKNoise *> *)noises selectionNoise:(GKNoise *)selection componentBoundaries:(NSArray<NSNumber *> *)boundaries
                  boundaryBlendDistances:(NSArray<NSNumber *> *)distances {
    GKNoise *noise = [self new];
    NSMutableArray *values = [NSMutableArray new];
    for (GKNoise *component in noises) [values addObject:component->_value];
    noise->_value = GKNoiseSelected(values, selection->_value, Doubles(boundaries), boundaries.count, Doubles(distances), distances.count);
    return noise;
}
- (instancetype)init { return [self initWithNoiseSource:[GKConstantNoiseSource new]]; }
- (instancetype)initWithNoiseSource:(GKNoiseSource *)source {
    return [self initWithNoiseSource:source gradientColors:@{@-1: Gray(0), @1: Gray(1)}];
}
- (instancetype)initWithNoiseSource:(GKNoiseSource *)source gradientColors:(NSDictionary<NSNumber *, SKColor *> *)colors {
    if ((self = [super init])) {
        _value = [source _noise];
        _gradientColors = [colors copy];
    }
    return self;
}

- (id)_noise { return _value; }
- (float)valueAtPosition:(vector_float2)position { return GKNoiseValue(_value, position.x, position.y); }

- (void)_change:(GKNoiseChange)change by:(vector_double3)amount { _value = GKNoiseChanged(_value, change, amount.x, amount.y, amount.z, nil); }
- (void)_change:(GKNoiseChange)change with:(GKNoise *)noise { _value = GKNoiseChanged(_value, change, 0, 0, 0, noise->_value); }

- (void)applyAbsoluteValue { [self _change:GKNoiseChangeAbsolute by:0]; }
- (void)clampWithLowerBound:(double)lower upperBound:(double)upper { [self _change:GKNoiseChangeClamp by:(vector_double3){lower, upper, 0}]; }
- (void)raiseToPower:(double)power { [self _change:GKNoiseChangePower by:power]; }
- (void)invert { [self _change:GKNoiseChangeInvert by:0]; }
- (void)applyTurbulenceWithFrequency:(double)frequency power:(double)power roughness:(int)roughness seed:(int32_t)seed {
    _value = GKNoiseTurbulent(_value, frequency, power, roughness, seed);
}
- (void)remapValuesToCurveWithControlPoints:(NSDictionary<NSNumber *, NSNumber *> *)points {
    NSArray *inputs = points.allKeys;
    _value = GKNoiseCurved(_value, Doubles(inputs), Doubles([points objectsForKeys:inputs notFoundMarker:@0]), inputs.count);
}
- (void)remapValuesToTerracesWithPeaks:(NSArray<NSNumber *> *)peaks terracesInverted:(BOOL)inverted {
    _value = GKNoiseTerraced(_value, Doubles(peaks), peaks.count, inverted);
}
- (void)moveBy:(vector_double3)delta { [self _change:GKNoiseChangeMove by:delta]; }
- (void)scaleBy:(vector_double3)factor { [self _change:GKNoiseChangeScale by:factor]; }
- (void)rotateBy:(vector_double3)radians { [self _change:GKNoiseChangeRotate by:radians]; }
- (void)addWithNoise:(GKNoise *)noise { [self _change:GKNoiseChangeAdd with:noise]; }
- (void)multiplyWithNoise:(GKNoise *)noise { [self _change:GKNoiseChangeMultiply with:noise]; }
- (void)minimumWithNoise:(GKNoise *)noise { [self _change:GKNoiseChangeMinimum with:noise]; }
- (void)maximumWithNoise:(GKNoise *)noise { [self _change:GKNoiseChangeMaximum with:noise]; }
- (void)raiseToPowerWithNoise:(GKNoise *)noise { [self _change:GKNoiseChangePowerNoise with:noise]; }
- (void)displaceXWithNoise:(GKNoise *)x yWithNoise:(GKNoise *)y zWithNoise:(GKNoise *)z { _value = GKNoiseDisplaced(_value, x->_value, y->_value, z->_value); }

@end

@implementation GKNoiseMap {
    id _grid;
    NSDictionary<NSNumber *, SKColor *> *_gradient;
}

+ (instancetype)noiseMapWithNoise:(GKNoise *)noise { return [[self alloc] initWithNoise:noise]; }
+ (instancetype)noiseMapWithNoise:(GKNoise *)noise size:(vector_double2)size origin:(vector_double2)origin sampleCount:(vector_int2)count seamless:(BOOL)seamless {
    return [[self alloc] initWithNoise:noise size:size origin:origin sampleCount:count seamless:seamless];
}
- (instancetype)init { return [self initWithNoise:[GKNoise new]]; }
- (instancetype)initWithNoise:(GKNoise *)noise {
    return [self initWithNoise:noise size:(vector_double2){1, 1} origin:(vector_double2){0, 0} sampleCount:(vector_int2){100, 100} seamless:NO];
}
- (instancetype)initWithNoise:(GKNoise *)noise size:(vector_double2)size origin:(vector_double2)origin sampleCount:(vector_int2)count seamless:(BOOL)seamless {
    if ((self = [super init])) {
        _size = size;
        _origin = origin;
        _sampleCount = count;
        _seamless = seamless;
        _grid = GKNoiseGridCreate([noise _noise], size, origin, count, seamless);
        _gradient = noise.gradientColors;
    }
    return self;
}

- (float)valueAtPosition:(vector_int2)position { return GKNoiseGridValue(_grid, position.x, position.y); }
- (float)interpolatedValueAtPosition:(vector_float2)position { return GKNoiseGridInterpolated(_grid, position); }
- (void)setValue:(float)value atPosition:(vector_int2)position { GKNoiseGridSetValue(_grid, position.x, position.y, value); }
- (NSDictionary<NSNumber *, SKColor *> *)_colors { return _gradient; }

@end
