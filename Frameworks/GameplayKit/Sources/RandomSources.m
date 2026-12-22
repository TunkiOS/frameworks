#import "Internal.h"

@interface GKRandomSource () {
@package
    id _generator;
}
- (instancetype)_initWithGenerator:(id)generator;
@end

/// The source every part of a program shares. It stays the same in archives and copies.
HIDDEN @interface GKSharedRandomSource : GKRandomSource
@end

@implementation GKRandomSource

+ (BOOL)supportsSecureCoding { return YES; }
+ (GKRandomSource *)sharedRandom {
    static GKRandomSource *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [GKSharedRandomSource new]; });
    return shared;
}

- (instancetype)init { return [self _initWithGenerator:GKGeneratorSystem()]; }
- (instancetype)_initWithGenerator:(id)generator {
    if ((self = [super init])) _generator = generator;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder { return [self init]; }
- (void)encodeWithCoder:(NSCoder *)coder {}
- (id)copyWithZone:(NSZone *)zone {
    GKRandomSource *copy = [[self.class allocWithZone:zone] init];
    copy->_generator = GKGeneratorCopy(_generator);
    return copy;
}

- (NSInteger)nextInt { return (int32_t)GKGeneratorNext(_generator); }
- (NSUInteger)nextIntWithUpperBound:(NSUInteger)upperBound { return GKGeneratorBelow(_generator, upperBound); }
- (float)nextUniform { return GKGeneratorUniform(_generator); }
- (BOOL)nextBool { return GKGeneratorBool(_generator); }

- (NSArray *)arrayByShufflingObjectsInArray:(NSArray *)array {
    NSInteger count = array.count, *order = calloc(count + 1, sizeof(NSInteger));
    GKShuffledOrder(count, order, ^(NSUInteger bound) { return [self nextIntWithUpperBound:bound]; });
    NSMutableArray *shuffled = [NSMutableArray arrayWithCapacity:count];
    for (NSInteger index = 0; index < count; index++) [shuffled addObject:array[order[index]]];
    free(order);
    return [shuffled copy];
}

@end

@implementation GKSharedRandomSource
- (id)copyWithZone:(NSZone *)zone { return self; }
- (instancetype)initWithCoder:(NSCoder *)coder { return (id)GKRandomSource.sharedRandom; }
@end

@implementation NSArray (GameplayKit)
- (NSArray *)shuffledArrayWithRandomSource:(GKRandomSource *)randomSource { return [randomSource arrayByShufflingObjectsInArray:self]; }
- (NSArray *)shuffledArray { return [GKRandomSource.sharedRandom arrayByShufflingObjectsInArray:self]; }
@end

@implementation GKARC4RandomSource {
    NSData *_seed;
}

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)init {
    uint8_t seed[16];
    arc4random_buf(seed, sizeof(seed));
    return [self initWithSeed:[NSData dataWithBytes:seed length:sizeof(seed)]];
}
- (instancetype)initWithSeed:(NSData *)seed {
    if (!seed.length) [NSException raise:NSInvalidArgumentException format:@"The seed of a %@ is empty", self.class];
    if ((self = [super _initWithGenerator:GKGeneratorARC4(seed.bytes, seed.length)])) _seed = [seed copy];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSUInteger length = 0;
    const uint8_t *bytes = [coder decodeBytesForKey:@"bytes" returnedLength:&length];
    if (!bytes) {
        NSData *data = [coder decodeObjectOfClass:NSData.class forKey:@"bytes"];
        bytes = data.bytes;
        length = data.length;
    }
    uint8_t positions[2] = {[coder decodeIntForKey:@"i"], [coder decodeIntForKey:@"j"]};
    if (length == 256) _generator = GKGeneratorARC4FromState(bytes, positions);
    _seed = [[coder decodeObjectOfClass:NSData.class forKey:@"seed"] copy] ?: _seed;
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    uint8_t bytes[256], positions[2];
    GKGeneratorARC4State(_generator, bytes, positions);
    [coder encodeBytes:bytes length:sizeof(bytes) forKey:@"bytes"];
    [coder encodeInt:positions[0] forKey:@"i"];
    [coder encodeInt:positions[1] forKey:@"j"];
    [coder encodeObject:_seed forKey:@"seed"];
}
- (id)copyWithZone:(NSZone *)zone {
    GKARC4RandomSource *copy = [super copyWithZone:zone];
    copy->_seed = _seed;
    return copy;
}

- (NSData *)seed { return _seed; }
- (void)setSeed:(NSData *)seed {
    _seed = [seed copy];
    GKGeneratorARC4Mix(_generator, seed.bytes, seed.length);
}
- (void)dropValuesWithCount:(NSUInteger)count { GKGeneratorARC4Drop(_generator, count); }

@end

@implementation GKLinearCongruentialRandomSource

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)init {
    uint64_t seed;
    arc4random_buf(&seed, sizeof(seed));
    return [self initWithSeed:seed];
}
- (instancetype)initWithSeed:(uint64_t)seed { return [super _initWithGenerator:GKGeneratorLinear(seed)]; }
- (instancetype)initWithCoder:(NSCoder *)coder { return [self initWithSeed:[coder decodeInt64ForKey:@"seed"]]; }
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeInt64:self.seed forKey:@"seed"];
}

// QUIRK: the seed is where the source is in its numbers now, not the one that it started with. Seen by reading it between
// numbers on macOS 27.0; pinned by `randomSources` in the tests.
- (uint64_t)seed { return GKGeneratorLinearState(_generator); }
- (void)setSeed:(uint64_t)seed { _generator = GKGeneratorLinear(seed); }

@end

@implementation GKMersenneTwisterRandomSource {
    uint64_t _seed;
}

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)init {
    uint64_t seed;
    arc4random_buf(&seed, sizeof(seed));
    return [self initWithSeed:seed];
}
- (instancetype)initWithSeed:(uint64_t)seed {
    if ((self = [super _initWithGenerator:GKGeneratorTwister(seed)])) _seed = seed;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self initWithSeed:[coder decodeInt64ForKey:@"seed"]])) return nil;
    NSData *words = [coder decodeObjectOfClass:NSData.class forKey:@"words"];
    if (words.length == 312 * sizeof(uint64_t)) _generator = GKGeneratorTwisterFromState(words.bytes, [coder decodeIntegerForKey:@"index"]) ?: _generator;
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    uint64_t words[312];
    NSInteger index = GKGeneratorTwisterState(_generator, words);
    [coder encodeInt64:_seed forKey:@"seed"];
    [coder encodeObject:[NSData dataWithBytes:words length:sizeof(words)] forKey:@"words"];
    [coder encodeInteger:index forKey:@"index"];
}
- (id)copyWithZone:(NSZone *)zone {
    GKMersenneTwisterRandomSource *copy = [super copyWithZone:zone];
    copy->_seed = _seed;
    return copy;
}

- (uint64_t)seed { return _seed; }
- (void)setSeed:(uint64_t)seed {
    _seed = seed;
    _generator = GKGeneratorTwister(seed);
}

@end

@interface GKRandomDistribution () {
@package
    id<GKRandom> _source;
}
@end

@implementation GKRandomDistribution

+ (instancetype)distributionWithLowestValue:(NSInteger)lowest highestValue:(NSInteger)highest {
    return [[self alloc] initWithRandomSource:GKRandomSource.sharedRandom lowestValue:lowest highestValue:highest];
}
+ (instancetype)distributionForDieWithSideCount:(NSInteger)sideCount { return [self distributionWithLowestValue:1 highestValue:sideCount]; }
+ (instancetype)d6 { return [self distributionForDieWithSideCount:6]; }
+ (instancetype)d20 { return [self distributionForDieWithSideCount:20]; }

- (instancetype)initWithRandomSource:(id<GKRandom>)source lowestValue:(NSInteger)lowest highestValue:(NSInteger)highest {
    if ((self = [super init])) {
        _source = source;
        _lowestValue = lowest;
        _highestValue = highest;
    }
    return self;
}

- (NSUInteger)numberOfPossibleOutcomes { return _highestValue - _lowestValue + 1; }
- (NSInteger)nextInt { return _lowestValue + (NSInteger)[_source nextIntWithUpperBound:self.numberOfPossibleOutcomes]; }
- (NSUInteger)nextIntWithUpperBound:(NSUInteger)upperBound {
    if ((NSInteger)upperBound < _lowestValue) [NSException raise:NSInvalidArgumentException format:@"upper bound provided is less than lowestInclusive"];
    return _lowestValue + [_source nextIntWithUpperBound:MIN((NSInteger)upperBound, _highestValue + 1) - _lowestValue];
}
// QUIRK: this is the next number divided by the highest, which never is 0 for a die. Seen with several ranges on
// macOS 27.0; pinned by `distributions` in the tests.
- (float)nextUniform { return (float)[self nextInt] / _highestValue; }
- (BOOL)nextBool { return [_source nextBool]; }

@end

@implementation GKGaussianDistribution

- (instancetype)initWithRandomSource:(id<GKRandom>)source lowestValue:(NSInteger)lowest highestValue:(NSInteger)highest {
    if ((self = [super initWithRandomSource:source lowestValue:lowest highestValue:highest])) {
        // Nearly all numbers are within three deviations of the mean.
        _mean = (lowest + highest) / 2.0f;
        _deviation = (highest - lowest) / 6.0f;
    }
    return self;
}
- (instancetype)initWithRandomSource:(id<GKRandom>)source mean:(float)mean deviation:(float)deviation {
    if ((self = [super initWithRandomSource:source lowestValue:mean - 3 * deviation highestValue:mean + 3 * deviation])) {
        _mean = mean;
        _deviation = deviation;
    }
    return self;
}

- (NSInteger)nextInt {
    float first = [_source nextUniform], second = [_source nextUniform];
    double number = round(GKNormal(first, second, _mean, _deviation));
    return MIN(MAX(number, self.lowestValue), self.highestValue);
}

@end

@implementation GKShuffledDistribution {
    // What is left of the numbers before each comes again.
    NSMutableArray<NSNumber *> *_left;
    NSNumber *_last;
}

- (NSInteger)nextInt {
    if (!_left.count) {
        NSInteger count = self.numberOfPossibleOutcomes;
        if (count < 1) return self.lowestValue;
        NSInteger *order = calloc(count, sizeof(NSInteger));
        id<GKRandom> source = _source;
        GKShuffledOrder(count, order, ^(NSUInteger bound) { return [source nextIntWithUpperBound:bound]; });
        _left = [NSMutableArray arrayWithCapacity:count];
        for (NSInteger index = 0; index < count; index++) [_left addObject:@(self.lowestValue + order[index])];
        free(order);
        // QUIRK: a round does not start with the number that ended the one before: its first and last change places. Seen
        // with a seeded source on macOS 27.0; pinned by `distributions` in the tests.
        if ([_left.lastObject isEqual:_last]) [_left exchangeObjectAtIndex:0 withObjectAtIndex:count - 1];
    }
    _last = _left.lastObject;
    [_left removeLastObject];
    return _last.integerValue;
}

@end
