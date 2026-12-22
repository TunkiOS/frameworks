// Particle systems. The stage emits and moves the particles.
#import "Internal.h"

@implementation SCNParticlePropertyController
- (instancetype)init {
    if ((self = [super init])) _inputScale = 1;
    return self;
}
+ (instancetype)controllerWithAnimation:(CAAnimation *)animation {
    SCNParticlePropertyController *controller = [self new];
    controller->_animation = animation;
    return controller;
}
SCNX_COPYING
SCNX_CODING
@end

@implementation SCNParticleSystem {
    SCNXAnimator *_animator;
    // The program's blocks, which nothing here calls.
    NSMutableArray *_handlers;
    NSMutableDictionary<NSNumber *, NSMutableArray *> *_modifiers;
}
- (instancetype)init {
    if ((self = [super init])) {
        _emissionDuration = 1;
        _loops = YES;
        _emittingDirection = (SCNVector3){0, 1, 0};
        _particleLifeSpan = 1;
        _imageSequenceColumnCount = _imageSequenceRowCount = 1;
        _particleColor = SCNXColor(1, 1, 1, 1);
        _particleSize = 1;
        _particleIntensity = 1;
        _particleMass = 1;
        _particleBounce = 0.7f;
        _particleFriction = 1;
        _speedFactor = 1;
    }
    return self;
}
+ (instancetype)particleSystem { return [self new]; }
+ (instancetype)particleSystemNamed:(NSString *)name inDirectory:(NSString *)directory {
    NSURL *url = [NSBundle.mainBundle URLForResource:name withExtension:nil subdirectory:directory]
        ?: [NSBundle.mainBundle URLForResource:name withExtension:@"scnp" subdirectory:directory];
    NSData *data = url ? [NSData dataWithContentsOfURL:url] : nil;
    return data ? [NSKeyedUnarchiver unarchivedObjectOfClass:self fromData:data error:NULL] : nil;
}
SCNX_ANIMATABLE
SCNX_ANIMATED(CGFloat, birthRate, setBirthRate, @"birthRate")
SCNX_ANIMATED(CGFloat, particleSize, setParticleSize, @"particleSize")
SCNX_ANIMATED(CGFloat, particleVelocity, setParticleVelocity, @"particleVelocity")
SCNX_ANIMATED(CGFloat, particleAngle, setParticleAngle, @"particleAngle")
SCNX_ANIMATED(CGFloat, particleAngularVelocity, setParticleAngularVelocity, @"particleAngularVelocity")
SCNX_ANIMATED(CGFloat, particleLifeSpan, setParticleLifeSpan, @"particleLifeSpan")
SCNX_ANIMATED(CGFloat, spreadingAngle, setSpreadingAngle, @"spreadingAngle")
SCNX_ANIMATED(CGFloat, particleIntensity, setParticleIntensity, @"particleIntensity")
SCNX_ANIMATED(CGFloat, stretchFactor, setStretchFactor, @"stretchFactor")
SCNX_ANIMATED(CGFloat, dampingFactor, setDampingFactor, @"dampingFactor")
SCNX_ANIMATED(CGFloat, speedFactor, setSpeedFactor, @"speedFactor")
- (void)reset { SCNXParticlesReset(self); }
- (void)handleEvent:(SCNParticleEvent)event forProperties:(NSArray<SCNParticleProperty> *)properties withBlock:(SCNParticleEventBlock)block {
    if (!_handlers) _handlers = [NSMutableArray new];
    [_handlers addObject:@[@(event), [properties copy], [block copy]]];
}
- (void)addModifierForProperties:(NSArray<SCNParticleProperty> *)properties atStage:(SCNParticleModifierStage)stage withBlock:(SCNParticleModifierBlock)block {
    if (!_modifiers) _modifiers = [NSMutableDictionary new];
    if (!_modifiers[@(stage)]) _modifiers[@(stage)] = [NSMutableArray new];
    [_modifiers[@(stage)] addObject:@[[properties copy], [block copy]]];
}
- (void)removeModifiersOfStage:(SCNParticleModifierStage)stage { [_modifiers removeObjectForKey:@(stage)]; }
- (void)removeAllModifiers { [_modifiers removeAllObjects]; }
- (id)copyWithZone:(NSZone *)zone {
    SCNParticleSystem *copy = [[self class] new];
    SCNXCopyState(self, copy);
    copy->_handlers = [_handlers mutableCopy];
    for (NSNumber *stage in _modifiers) for (NSArray *modifier in _modifiers[stage]) [copy addModifierForProperties:modifier[0] atStage:stage.integerValue withBlock:modifier[1]];
    for (NSString *key in _animator.keys) [copy addAnimationPlayer:[[_animator playerForKey:key] copy] forKey:key];
    return copy;
}
SCNX_CODING
@end
