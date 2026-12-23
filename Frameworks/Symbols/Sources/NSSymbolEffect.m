#import <Symbols/Symbols.h>
#import <objc/runtime.h>

// The values that describe a symbol animation: options for how it repeats
// and how fast it runs, the effects, and the content transitions. They hold
// state only; drawing them is up to the frameworks that show symbols.

// How an animation repeats, as kept in an archive under _repeatBehavior.
typedef NS_ENUM(NSInteger, SymbolsRepeatKind) {
    SymbolsRepeatDefault = 0,   // as the effect itself prefers
    SymbolsRepeatPeriodic = 1,  // again and again
    SymbolsRepeatCounted = 2,   // a set number of times
};

// The keys of an archive, as the system's archives name them.
static NSString *const RepeatBehaviorKey = @"_repeatBehavior";
static NSString *const RepeatCountKey = @"_repeatCount";
static NSString *const RepeatDelayKey = @"_repeatDelay";
static NSString *const PrefersContinuousKey = @"_prefersContinuous";
static NSString *const SpeedKey = @"_speed";
static NSString *const EffectTypeKey = @"_effectType";

#pragma mark - Repeat behaviors

@interface NSSymbolEffectOptionsRepeatBehavior () {
@package
    SymbolsRepeatKind _kind;
    NSInteger _count;
    NSNumber *_delay;
    BOOL _prefersContinuous;
}
@end

@implementation NSSymbolEffectOptionsRepeatBehavior

+ (BOOL)supportsSecureCoding { return YES; }

/// A behavior of a kind, a count, an optional delay and a preference for
/// running without a pause.
+ (instancetype)behaviorOfKind:(SymbolsRepeatKind)kind count:(NSInteger)count delay:(NSNumber *)delay continuous:(BOOL)continuous {
    NSSymbolEffectOptionsRepeatBehavior *behavior = [super new];
    behavior->_kind = kind;
    behavior->_count = count;
    behavior->_delay = delay;
    behavior->_prefersContinuous = continuous;
    return behavior;
}

// QUIRK: a periodic behavior with a count is kept as a counted repeat, and
// one without as an endless one, its count 1; continuous is periodic with a
// preference for no pause. Observed in the archives of macOS 27.0, pinned by
// the Symbols tests.
+ (instancetype)behaviorPeriodic {
    return [self behaviorOfKind:SymbolsRepeatPeriodic count:1 delay:nil continuous:NO];
}

+ (instancetype)behaviorPeriodicWithCount:(NSInteger)count {
    return [self behaviorOfKind:SymbolsRepeatCounted count:count delay:nil continuous:NO];
}

+ (instancetype)behaviorPeriodicWithDelay:(double)delay {
    return [self behaviorOfKind:SymbolsRepeatPeriodic count:1 delay:@(delay) continuous:NO];
}

+ (instancetype)behaviorPeriodicWithCount:(NSInteger)count delay:(double)delay {
    return [self behaviorOfKind:SymbolsRepeatCounted count:count delay:@(delay) continuous:NO];
}

+ (instancetype)behaviorContinuous {
    return [self behaviorOfKind:SymbolsRepeatPeriodic count:1 delay:nil continuous:YES];
}

- (id)copyWithZone:(NSZone *)zone {
    return [[self class] behaviorOfKind:_kind count:_count delay:_delay continuous:_prefersContinuous];
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_kind forKey:RepeatBehaviorKey];
    [coder encodeInteger:_count forKey:RepeatCountKey];
    [coder encodeObject:_delay forKey:RepeatDelayKey];
    [coder encodeBool:_prefersContinuous forKey:PrefersContinuousKey];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _kind = [coder decodeIntegerForKey:RepeatBehaviorKey];
        _count = [coder containsValueForKey:RepeatCountKey] ? [coder decodeIntegerForKey:RepeatCountKey] : 1;
        _delay = [coder decodeObjectOfClass:NSNumber.class forKey:RepeatDelayKey];
        _prefersContinuous = [coder decodeBoolForKey:PrefersContinuousKey];
    }
    return self;
}

@end

#pragma mark - Options

@implementation NSSymbolEffectOptions {
    SymbolsRepeatKind _kind;
    NSInteger _count;
    NSNumber *_delay;
    BOOL _prefersContinuous;
    double _speed;
}

+ (BOOL)supportsSecureCoding { return YES; }

/// The options as they are before anything is asked of them: the effect's
/// own repeating, at normal speed.
+ (instancetype)options {
    NSSymbolEffectOptions *options = [super new];
    options->_kind = SymbolsRepeatDefault;
    options->_count = 1;
    options->_speed = 1;
    return options;
}

- (id)copyWithZone:(NSZone *)zone {
    NSSymbolEffectOptions *copy = [[self class] options];
    copy->_kind = _kind;
    copy->_count = _count;
    copy->_delay = _delay;
    copy->_prefersContinuous = _prefersContinuous;
    copy->_speed = _speed;
    return copy;
}

/// A copy repeating in a way, with no delay and no preference for running
/// without a pause.
- (instancetype)repeatingOfKind:(SymbolsRepeatKind)kind count:(NSInteger)count {
    NSSymbolEffectOptions *copy = [self copy];
    copy->_kind = kind;
    copy->_count = count;
    copy->_delay = nil;
    copy->_prefersContinuous = NO;
    return copy;
}

+ (instancetype)optionsWithRepeating { return [[self options] optionsWithRepeating]; }
- (instancetype)optionsWithRepeating { return [self repeatingOfKind:SymbolsRepeatPeriodic count:1]; }

+ (instancetype)optionsWithNonRepeating { return [[self options] optionsWithNonRepeating]; }
- (instancetype)optionsWithNonRepeating { return [self repeatingOfKind:SymbolsRepeatCounted count:1]; }

+ (instancetype)optionsWithRepeatCount:(NSInteger)count { return [[self options] optionsWithRepeatCount:count]; }
- (instancetype)optionsWithRepeatCount:(NSInteger)count { return [self repeatingOfKind:SymbolsRepeatCounted count:count]; }

+ (instancetype)optionsWithSpeed:(double)speed { return [[self options] optionsWithSpeed:speed]; }
- (instancetype)optionsWithSpeed:(double)speed {
    NSSymbolEffectOptions *copy = [self copy];
    copy->_speed = speed;
    return copy;
}

+ (instancetype)optionsWithRepeatBehavior:(NSSymbolEffectOptionsRepeatBehavior *)behavior {
    return [[self options] optionsWithRepeatBehavior:behavior];
}

- (instancetype)optionsWithRepeatBehavior:(NSSymbolEffectOptionsRepeatBehavior *)behavior {
    NSSymbolEffectOptions *copy = [self copy];
    copy->_kind = behavior->_kind;
    copy->_count = behavior->_count;
    copy->_delay = behavior->_delay;
    copy->_prefersContinuous = behavior->_prefersContinuous;
    return copy;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_kind forKey:RepeatBehaviorKey];
    [coder encodeInteger:_count forKey:RepeatCountKey];
    [coder encodeObject:_delay forKey:RepeatDelayKey];
    [coder encodeBool:_prefersContinuous forKey:PrefersContinuousKey];
    [coder encodeDouble:_speed forKey:SpeedKey];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _kind = [coder decodeIntegerForKey:RepeatBehaviorKey];
        _count = [coder containsValueForKey:RepeatCountKey] ? [coder decodeIntegerForKey:RepeatCountKey] : 1;
        _delay = [coder decodeObjectOfClass:NSNumber.class forKey:RepeatDelayKey];
        _prefersContinuous = [coder decodeBoolForKey:PrefersContinuousKey];
        _speed = [coder containsValueForKey:SpeedKey] ? [coder decodeDoubleForKey:SpeedKey] : 1;
    }
    return self;
}

@end

#pragma mark - Effects and transitions

// The number an archive gives each kind of effect and transition.
// QUIRK: these numbers are what the system's archives hold under
// _effectType; observed on macOS 27.0, pinned by the Symbols tests.
typedef NS_ENUM(NSInteger, SymbolsEffectType) {
    SymbolsEffectVariableColor = 1,
    SymbolsEffectPulse = 2,
    SymbolsEffectBounce = 3,
    SymbolsEffectScale = 4,
    SymbolsEffectAppear = 5,
    SymbolsEffectDisappear = 6,
    SymbolsTransitionReplace = 7,
    SymbolsTransitionAutomatic = 8,
    SymbolsEffectWiggle = 9,
    SymbolsEffectRotate = 10,
    SymbolsTransitionMagicReplace = 11,
    SymbolsEffectBreathe = 12,
    SymbolsEffectDrawOn = 13,
    SymbolsEffectDrawOff = 14,
};

// What part of a symbol moves: as the effect prefers, each layer in turn,
// the whole symbol at once, or each layer by itself.
typedef NS_ENUM(NSInteger, SymbolsLayering) {
    SymbolsLayeringDefault,
    SymbolsLayeringByLayer,
    SymbolsLayeringWholeSymbol,
    SymbolsLayeringIndividually,
};

// The variant of one effect, its direction or style. 0 is the effect's own.
// The variable color flags are kept apart in `options`.
enum {
    SymbolsVariantUp = 1, SymbolsVariantDown, SymbolsVariantClockwise, SymbolsVariantCounterClockwise,
    SymbolsVariantLeft, SymbolsVariantRight, SymbolsVariantForward, SymbolsVariantBackward,
    SymbolsVariantCustomAngle, SymbolsVariantPulse, SymbolsVariantPlain,
    SymbolsVariantDownUp, SymbolsVariantUpUp, SymbolsVariantOffUp,
};

// Flags of variable color and draw effects.
enum {
    SymbolsIterative = 1 << 0, SymbolsCumulative = 1 << 1,
    SymbolsReversing = 1 << 2, SymbolsNonReversing = 1 << 3,
    SymbolsHideInactive = 1 << 4, SymbolsDimInactive = 1 << 5,
    SymbolsReversed = 1 << 6, SymbolsNonReversed = 1 << 7,
};

/// The state every effect and transition has.
typedef struct {
    SymbolsEffectType type;
    SymbolsLayering layering;
    NSInteger variant;
    NSUInteger flags;
    double angle;
} SymbolsEffectState;

@interface NSSymbolEffect () {
@package
    SymbolsEffectState _state;
}
+ (instancetype)effectWithVariant:(NSInteger)variant;
- (instancetype)changed:(void (^)(SymbolsEffectState *state))change;
@end

@interface NSSymbolContentTransition () {
@package
    SymbolsEffectState _state;
    NSSymbolReplaceContentTransition *_fallback;
}
+ (instancetype)transitionWithVariant:(NSInteger)variant;
@end

/// The type each concrete class has.
static SymbolsEffectType TypeOfClass(Class cls) {
    static NSDictionary<NSString *, NSNumber *> *types;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        types = @{
            @"NSSymbolVariableColorEffect": @(SymbolsEffectVariableColor), @"NSSymbolPulseEffect": @(SymbolsEffectPulse),
            @"NSSymbolBounceEffect": @(SymbolsEffectBounce), @"NSSymbolScaleEffect": @(SymbolsEffectScale),
            @"NSSymbolAppearEffect": @(SymbolsEffectAppear), @"NSSymbolDisappearEffect": @(SymbolsEffectDisappear),
            @"NSSymbolReplaceContentTransition": @(SymbolsTransitionReplace),
            @"NSSymbolAutomaticContentTransition": @(SymbolsTransitionAutomatic),
            @"NSSymbolWiggleEffect": @(SymbolsEffectWiggle), @"NSSymbolRotateEffect": @(SymbolsEffectRotate),
            @"NSSymbolMagicReplaceContentTransition": @(SymbolsTransitionMagicReplace),
            @"NSSymbolBreatheEffect": @(SymbolsEffectBreathe), @"NSSymbolDrawOnEffect": @(SymbolsEffectDrawOn),
            @"NSSymbolDrawOffEffect": @(SymbolsEffectDrawOff),
        };
    });
    // A subclass made by a program takes its type from the nearest of ours.
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        NSNumber *type = types[NSStringFromClass(c)];
        if (type != nil) return type.integerValue;
    }
    return 0;
}

@implementation NSSymbolEffect

+ (BOOL)supportsSecureCoding { return YES; }

/// An effect of the receiving class in a variant.
+ (instancetype)effectWithVariant:(NSInteger)variant {
    NSSymbolEffect *effect = [super new];
    effect->_state = (SymbolsEffectState){ .type = TypeOfClass(self), .variant = variant };
    return effect;
}

/// A copy with the state changed by a block.
- (instancetype)changed:(void (^)(SymbolsEffectState *state))change {
    NSSymbolEffect *copy = [self copy];
    change(&copy->_state);
    return copy;
}

- (id)copyWithZone:(NSZone *)zone {
    NSSymbolEffect *copy = [[self class] effectWithVariant:_state.variant];
    copy->_state = _state;
    return copy;
}

// QUIRK: an archive keeps only the kind of effect, not its variant or
// layering; observed on macOS 27.0, pinned by the Symbols tests.
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_state.type forKey:EffectTypeKey];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _state.type = TypeOfClass([self class]);
    }
    return self;
}

@end

/// The layering variants every effect class has.
#define SYMBOLS_LAYERING \
    - (instancetype)effectWithByLayer { return [self changed:^(SymbolsEffectState *s) { s->layering = SymbolsLayeringByLayer; }]; } \
    - (instancetype)effectWithWholeSymbol { return [self changed:^(SymbolsEffectState *s) { s->layering = SymbolsLayeringWholeSymbol; }]; }

@implementation NSSymbolPulseEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
SYMBOLS_LAYERING
@end

@implementation NSSymbolBounceEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
+ (instancetype)bounceUpEffect { return [self effectWithVariant:SymbolsVariantUp]; }
+ (instancetype)bounceDownEffect { return [self effectWithVariant:SymbolsVariantDown]; }
SYMBOLS_LAYERING
@end

@implementation NSSymbolVariableColorEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }

/// A copy with one flag of a pair set and the other cleared.
- (instancetype)setting:(NSUInteger)flag clearing:(NSUInteger)other {
    return [self changed:^(SymbolsEffectState *s) { s->flags = (s->flags & ~other) | flag; }];
}

- (instancetype)effectWithIterative { return [self setting:SymbolsIterative clearing:SymbolsCumulative]; }
- (instancetype)effectWithCumulative { return [self setting:SymbolsCumulative clearing:SymbolsIterative]; }
- (instancetype)effectWithReversing { return [self setting:SymbolsReversing clearing:SymbolsNonReversing]; }
- (instancetype)effectWithNonReversing { return [self setting:SymbolsNonReversing clearing:SymbolsReversing]; }
- (instancetype)effectWithHideInactiveLayers { return [self setting:SymbolsHideInactive clearing:SymbolsDimInactive]; }
- (instancetype)effectWithDimInactiveLayers { return [self setting:SymbolsDimInactive clearing:SymbolsHideInactive]; }
@end

@implementation NSSymbolScaleEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
+ (instancetype)scaleUpEffect { return [self effectWithVariant:SymbolsVariantUp]; }
+ (instancetype)scaleDownEffect { return [self effectWithVariant:SymbolsVariantDown]; }
SYMBOLS_LAYERING
@end

@implementation NSSymbolAppearEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
+ (instancetype)appearUpEffect { return [self effectWithVariant:SymbolsVariantUp]; }
+ (instancetype)appearDownEffect { return [self effectWithVariant:SymbolsVariantDown]; }
SYMBOLS_LAYERING
@end

@implementation NSSymbolDisappearEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
+ (instancetype)disappearUpEffect { return [self effectWithVariant:SymbolsVariantUp]; }
+ (instancetype)disappearDownEffect { return [self effectWithVariant:SymbolsVariantDown]; }
SYMBOLS_LAYERING
@end

@implementation NSSymbolWiggleEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
+ (instancetype)wiggleClockwiseEffect { return [self effectWithVariant:SymbolsVariantClockwise]; }
+ (instancetype)wiggleCounterClockwiseEffect { return [self effectWithVariant:SymbolsVariantCounterClockwise]; }
+ (instancetype)wiggleLeftEffect { return [self effectWithVariant:SymbolsVariantLeft]; }
+ (instancetype)wiggleRightEffect { return [self effectWithVariant:SymbolsVariantRight]; }
+ (instancetype)wiggleUpEffect { return [self effectWithVariant:SymbolsVariantUp]; }
+ (instancetype)wiggleDownEffect { return [self effectWithVariant:SymbolsVariantDown]; }
+ (instancetype)wiggleForwardEffect { return [self effectWithVariant:SymbolsVariantForward]; }
+ (instancetype)wiggleBackwardEffect { return [self effectWithVariant:SymbolsVariantBackward]; }
+ (instancetype)wiggleCustomAngleEffect:(double)angle {
    NSSymbolWiggleEffect *effect = [self effectWithVariant:SymbolsVariantCustomAngle];
    effect->_state.angle = angle;
    return effect;
}
SYMBOLS_LAYERING
@end

@implementation NSSymbolRotateEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
+ (instancetype)rotateClockwiseEffect { return [self effectWithVariant:SymbolsVariantClockwise]; }
+ (instancetype)rotateCounterClockwiseEffect { return [self effectWithVariant:SymbolsVariantCounterClockwise]; }
SYMBOLS_LAYERING
@end

@implementation NSSymbolBreatheEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
+ (instancetype)breathePulseEffect { return [self effectWithVariant:SymbolsVariantPulse]; }
+ (instancetype)breathePlainEffect { return [self effectWithVariant:SymbolsVariantPlain]; }
SYMBOLS_LAYERING
@end

@implementation NSSymbolDrawOnEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
SYMBOLS_LAYERING
- (instancetype)effectWithIndividually { return [self changed:^(SymbolsEffectState *s) { s->layering = SymbolsLayeringIndividually; }]; }
@end

@implementation NSSymbolDrawOffEffect
+ (instancetype)effect { return [self effectWithVariant:0]; }
SYMBOLS_LAYERING
- (instancetype)effectWithIndividually { return [self changed:^(SymbolsEffectState *s) { s->layering = SymbolsLayeringIndividually; }]; }
- (instancetype)effectWithReversed { return [self changed:^(SymbolsEffectState *s) { s->flags = (s->flags & ~SymbolsNonReversed) | SymbolsReversed; }]; }
- (instancetype)effectWithNonReversed { return [self changed:^(SymbolsEffectState *s) { s->flags = (s->flags & ~SymbolsReversed) | SymbolsNonReversed; }]; }
@end

@implementation NSSymbolContentTransition

+ (BOOL)supportsSecureCoding { return YES; }

/// A transition of the receiving class in a variant.
+ (instancetype)transitionWithVariant:(NSInteger)variant {
    NSSymbolContentTransition *transition = [super new];
    transition->_state = (SymbolsEffectState){ .type = TypeOfClass(self), .variant = variant };
    return transition;
}

- (id)copyWithZone:(NSZone *)zone {
    NSSymbolContentTransition *copy = [[self class] transitionWithVariant:_state.variant];
    copy->_state = _state;
    copy->_fallback = _fallback;
    return copy;
}

- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_state.type forKey:EffectTypeKey];
}

- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super init])) {
        _state.type = TypeOfClass([self class]);
    }
    return self;
}

@end

@implementation NSSymbolMagicReplaceContentTransition
@end

@implementation NSSymbolReplaceContentTransition
+ (instancetype)transition { return [self transitionWithVariant:0]; }
+ (instancetype)replaceDownUpTransition { return [self transitionWithVariant:SymbolsVariantDownUp]; }
+ (instancetype)replaceUpUpTransition { return [self transitionWithVariant:SymbolsVariantUpUp]; }
+ (instancetype)replaceOffUpTransition { return [self transitionWithVariant:SymbolsVariantOffUp]; }

- (instancetype)transitionWithLayering:(SymbolsLayering)layering {
    NSSymbolReplaceContentTransition *copy = [self copy];
    copy->_state.layering = layering;
    return copy;
}

- (instancetype)transitionWithByLayer { return [self transitionWithLayering:SymbolsLayeringByLayer]; }
- (instancetype)transitionWithWholeSymbol { return [self transitionWithLayering:SymbolsLayeringWholeSymbol]; }

+ (NSSymbolMagicReplaceContentTransition *)magicTransitionWithFallback:(NSSymbolReplaceContentTransition *)fallback {
    NSSymbolMagicReplaceContentTransition *magic = [NSSymbolMagicReplaceContentTransition transitionWithVariant:0];
    magic->_fallback = [fallback copy];
    return magic;
}
@end

@implementation NSSymbolAutomaticContentTransition
+ (instancetype)transition { return [self transitionWithVariant:0]; }
@end
