// Physics: bodies, their shapes, what joins them, fields, and the world they're in. The stage moves them.
#import "Internal.h"

enum { PushForce, PushImpulse, PushForceAt, PushImpulseAt, PushTorque, PushAngularImpulse, PushClear, PushPlace, PushRest, PushVelocity, PushAngularVelocity };

@implementation SCNPhysicsBody {
    SCNVector3 _velocity;
    SCNVector4 _angularVelocity;
}
- (instancetype)init {
    if ((self = [super init])) {
        _type = SCNPhysicsBodyTypeDynamic;
        _mass = 1;
        _usesDefaultMomentOfInertia = YES;
        _friction = _restitution = 0.5;
        _allowsResting = YES;
        _damping = _angularDamping = 0.1;
        _velocityFactor = _angularVelocityFactor = (SCNVector3){1, 1, 1};
        _categoryBitMask = SCNPhysicsCollisionCategoryDefault;
        _collisionBitMask = SCNPhysicsCollisionCategoryAll;
        _affectedByGravity = YES;
        _linearRestingThreshold = _angularRestingThreshold = 0.1;
    }
    return self;
}
+ (instancetype)staticBody { return [self bodyWithType:SCNPhysicsBodyTypeStatic shape:nil]; }
+ (instancetype)dynamicBody { return [self bodyWithType:SCNPhysicsBodyTypeDynamic shape:nil]; }
+ (instancetype)kinematicBody { return [self bodyWithType:SCNPhysicsBodyTypeKinematic shape:nil]; }
+ (instancetype)bodyWithType:(SCNPhysicsBodyType)type shape:(SCNPhysicsShape *)shape {
    SCNPhysicsBody *body = [self new];
    body->_physicsShape = shape;
    if (type != SCNPhysicsBodyTypeDynamic) body.type = type;
    return body;
}
- (void)setType:(SCNPhysicsBodyType)type {
    _type = type;
    _mass = type == SCNPhysicsBodyTypeDynamic ? 1 : 0;
    // What's fixed doesn't touch what's fixed.
    _categoryBitMask = type == SCNPhysicsBodyTypeStatic ? SCNPhysicsCollisionCategoryStatic : SCNPhysicsCollisionCategoryDefault;
    _collisionBitMask = type == SCNPhysicsBodyTypeStatic ? ~(NSUInteger)SCNPhysicsCollisionCategoryStatic : SCNPhysicsCollisionCategoryAll;
}
- (SCNVector3)velocity {
    SCNVector4 now = SCNXBodyVelocity(self, NO, (SCNVector4){_velocity.x, _velocity.y, _velocity.z, 0});
    return (SCNVector3){now.x, now.y, now.z};
}
- (void)setVelocity:(SCNVector3)velocity {
    _velocity = velocity;
    SCNXBodyPush(self, PushVelocity, (SCNVector4){velocity.x, velocity.y, velocity.z, 0}, SCNVector3Zero);
}
- (SCNVector4)angularVelocity { return SCNXBodyVelocity(self, YES, _angularVelocity); }
- (void)setAngularVelocity:(SCNVector4)velocity {
    _angularVelocity = velocity;
    SCNXBodyPush(self, PushAngularVelocity, velocity, SCNVector3Zero);
}
- (BOOL)isResting { return SCNXBodyRests(self); }
- (void)setResting:(BOOL)resting { SCNXBodyPush(self, PushRest, (SCNVector4){resting, 0, 0, 0}, SCNVector3Zero); }
- (void)applyForce:(SCNVector3)f impulse:(BOOL)impulse { SCNXBodyPush(self, impulse ? PushImpulse : PushForce, (SCNVector4){f.x, f.y, f.z, 0}, SCNVector3Zero); }
- (void)applyForce:(SCNVector3)f atPosition:(SCNVector3)position impulse:(BOOL)impulse {
    SCNXBodyPush(self, impulse ? PushImpulseAt : PushForceAt, (SCNVector4){f.x, f.y, f.z, 0}, position);
}
- (void)applyTorque:(SCNVector4)torque impulse:(BOOL)impulse { SCNXBodyPush(self, impulse ? PushAngularImpulse : PushTorque, torque, SCNVector3Zero); }
- (void)clearAllForces { SCNXBodyPush(self, PushClear, SCNVector4Zero, SCNVector3Zero); }
- (void)resetTransform { SCNXBodyPush(self, PushPlace, SCNVector4Zero, SCNVector3Zero); }

- (id)copyWithZone:(NSZone *)zone {
    SCNPhysicsBody *copy = [[self class] new];
    SCNXCopyState(self, copy);
    copy->_scnx_node = nil;
    copy->_velocity = self.velocity;
    copy->_angularVelocity = self.angularVelocity;
    return copy;
}
SCNX_CODING
@end

@implementation SCNPhysicsShape
+ (instancetype)scnx_shapeOf:(id)source options:(NSDictionary *)options transforms:(NSArray *)transforms {
    SCNPhysicsShape *shape = [self new];
    shape->_sourceObject = source;
    shape->_options = [options copy];
    shape->_transforms = [transforms copy];
    return shape;
}
+ (instancetype)shapeWithGeometry:(SCNGeometry *)geometry options:(NSDictionary *)options { return [self scnx_shapeOf:geometry options:options transforms:nil]; }
+ (instancetype)shapeWithNode:(SCNNode *)node options:(NSDictionary *)options { return [self scnx_shapeOf:node options:options transforms:nil]; }
+ (instancetype)shapeWithShapes:(NSArray<SCNPhysicsShape *> *)shapes transforms:(NSArray<NSValue *> *)transforms {
    return [self scnx_shapeOf:[shapes copy] options:nil transforms:transforms];
}
SCNX_COPYING
SCNX_CODING
@end

@implementation SCNPhysicsContact
+ (instancetype)scnx_contact:(SCNNode *)a :(SCNNode *)b point:(SCNVector3)point normal:(SCNVector3)normal impulse:(CGFloat)impulse
                 penetration:(CGFloat)penetration fraction:(CGFloat)fraction {
    return [[self alloc] initWithNodeA:a nodeB:b point:point normal:normal impulse:impulse penetration:penetration fraction:fraction];
}
- (instancetype)initWithNodeA:(SCNNode *)a nodeB:(SCNNode *)b point:(SCNVector3)point normal:(SCNVector3)normal
                      impulse:(CGFloat)impulse penetration:(CGFloat)penetration fraction:(CGFloat)fraction {
    if ((self = [super init])) {
        _nodeA = a;
        _nodeB = b;
        _contactPoint = point;
        _contactNormal = normal;
        _collisionImpulse = impulse;
        _penetrationDistance = penetration;
        _sweepTestFraction = fraction;
    }
    return self;
}
@end

// MARK: Joints

@implementation SCNPhysicsBehavior
SCNX_CODING
@end

@implementation SCNPhysicsHingeJoint
+ (instancetype)jointWithBodyA:(SCNPhysicsBody *)a axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(SCNPhysicsBody *)b axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB {
    SCNPhysicsHingeJoint *joint = [self new];
    joint->_bodyA = a; joint->_axisA = axisA; joint->_anchorA = anchorA;
    joint->_bodyB = b; joint->_axisB = axisB; joint->_anchorB = anchorB;
    return joint;
}
+ (instancetype)jointWithBody:(SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor {
    SCNPhysicsHingeJoint *joint = [self new];
    joint->_bodyA = body; joint->_axisA = axis; joint->_anchorA = anchor;
    return joint;
}
@end

@implementation SCNPhysicsBallSocketJoint
+ (instancetype)jointWithBodyA:(SCNPhysicsBody *)a anchorA:(SCNVector3)anchorA bodyB:(SCNPhysicsBody *)b anchorB:(SCNVector3)anchorB {
    SCNPhysicsBallSocketJoint *joint = [self new];
    joint->_bodyA = a; joint->_anchorA = anchorA;
    joint->_bodyB = b; joint->_anchorB = anchorB;
    return joint;
}
+ (instancetype)jointWithBody:(SCNPhysicsBody *)body anchor:(SCNVector3)anchor {
    SCNPhysicsBallSocketJoint *joint = [self new];
    joint->_bodyA = body; joint->_anchorA = anchor;
    return joint;
}
@end

@implementation SCNPhysicsSliderJoint
- (instancetype)init {
    if ((self = [super init])) {
        _minimumLinearLimit = -INFINITY;
        _maximumLinearLimit = INFINITY;
        _minimumAngularLimit = -M_PI;
        _maximumAngularLimit = M_PI;
        _motorMaximumForce = _motorMaximumTorque = 1;
    }
    return self;
}
+ (instancetype)jointWithBodyA:(SCNPhysicsBody *)a axisA:(SCNVector3)axisA anchorA:(SCNVector3)anchorA bodyB:(SCNPhysicsBody *)b axisB:(SCNVector3)axisB anchorB:(SCNVector3)anchorB {
    SCNPhysicsSliderJoint *joint = [self new];
    joint->_bodyA = a; joint->_axisA = axisA; joint->_anchorA = anchorA;
    joint->_bodyB = b; joint->_axisB = axisB; joint->_anchorB = anchorB;
    return joint;
}
+ (instancetype)jointWithBody:(SCNPhysicsBody *)body axis:(SCNVector3)axis anchor:(SCNVector3)anchor {
    SCNPhysicsSliderJoint *joint = [self new];
    joint->_bodyA = body; joint->_axisA = axis; joint->_anchorA = anchor;
    return joint;
}
@end

@implementation SCNPhysicsConeTwistJoint
- (instancetype)init {
    if ((self = [super init])) _frameA = _frameB = SCNMatrix4Identity;
    return self;
}
+ (instancetype)jointWithBodyA:(SCNPhysicsBody *)a frameA:(SCNMatrix4)frameA bodyB:(SCNPhysicsBody *)b frameB:(SCNMatrix4)frameB {
    SCNPhysicsConeTwistJoint *joint = [self new];
    joint->_bodyA = a; joint->_frameA = frameA;
    joint->_bodyB = b; joint->_frameB = frameB;
    return joint;
}
+ (instancetype)jointWithBody:(SCNPhysicsBody *)body frame:(SCNMatrix4)frame {
    SCNPhysicsConeTwistJoint *joint = [self new];
    joint->_bodyA = body; joint->_frameA = frame;
    return joint;
}
@end

// MARK: Vehicles

@implementation SCNPhysicsVehicleWheel
- (instancetype)init {
    if ((self = [super init])) {
        _suspensionStiffness = 2;
        _suspensionCompression = 4.4;
        _suspensionDamping = 2.3;
        _maximumSuspensionTravel = 500;
        _frictionSlip = 1;
        _maximumSuspensionForce = 6000;
        _steeringAxis = (SCNVector3){0, -1, 0};
        _axle = (SCNVector3){-1, 0, 0};
        _suspensionRestLength = 1.6;
    }
    return self;
}
+ (instancetype)wheelWithNode:(SCNNode *)node {
    SCNPhysicsVehicleWheel *wheel = [self new];
    wheel->_node = node;
    SCNVector3 low, high;
    // A wheel is as big as its node looks, and is where the node is.
    if ([node getBoundingBoxMin:&low max:&high]) wheel->_radius = MAX(high.y - low.y, high.z - low.z) / 2;
    wheel->_connectionPosition = node.position;
    return wheel;
}
SCNX_COPYING
SCNX_CODING
@end

@implementation SCNPhysicsVehicle {
    NSMutableData *_controls;
}
+ (instancetype)vehicleWithChassisBody:(SCNPhysicsBody *)chassis wheels:(NSArray<SCNPhysicsVehicleWheel *> *)wheels {
    SCNPhysicsVehicle *vehicle = [self new];
    vehicle->_chassisBody = chassis;
    vehicle->_wheels = [wheels copy];
    return vehicle;
}
- (double *)scnx_controls {
    NSUInteger size = _wheels.count * 3 * sizeof(double);
    if (_controls.length != size) _controls = [NSMutableData dataWithLength:size];
    return _controls.mutableBytes;
}
- (CGFloat)speedInKilometersPerHour { return SCNXVehicleSpeed(self) * 3.6; }
- (void)scnx_set:(NSInteger)control of:(NSInteger)wheel to:(CGFloat)value {
    if (wheel >= 0 && wheel < (NSInteger)_wheels.count) self.scnx_controls[wheel * 3 + control] = value;
}
- (void)applyEngineForce:(CGFloat)value forWheelAtIndex:(NSInteger)index { [self scnx_set:0 of:index to:value]; }
- (void)setSteeringAngle:(CGFloat)value forWheelAtIndex:(NSInteger)index { [self scnx_set:1 of:index to:value]; }
- (void)applyBrakingForce:(CGFloat)value forWheelAtIndex:(NSInteger)index { [self scnx_set:2 of:index to:value]; }
@end

// MARK: Fields

@implementation SCNPhysicsField
- (instancetype)init {
    if ((self = [super init])) {
        _strength = 1;
        _minimumDistance = 1e-6f;
        _active = YES;
        _halfExtent = (SCNVector3){FLT_MAX, FLT_MAX, FLT_MAX};
        _direction = (SCNVector3){0, -1, 0};
        _categoryBitMask = NSUIntegerMax;
    }
    return self;
}
+ (SCNPhysicsField *)scnx_field:(NSInteger)kind smoothness:(CGFloat)smoothness speed:(CGFloat)speed {
    SCNPhysicsField *field = [self new];
    field->_scnx_kind = kind;
    field->_scnx_smoothness = smoothness;
    field->_scnx_animationSpeed = speed;
    return field;
}
+ (SCNPhysicsField *)dragField { return [self scnx_field:0 smoothness:0 speed:0]; }
+ (SCNPhysicsField *)vortexField { return [self scnx_field:1 smoothness:0 speed:0]; }
+ (SCNPhysicsField *)radialGravityField { return [self scnx_field:2 smoothness:0 speed:0]; }
+ (SCNPhysicsField *)linearGravityField { return [self scnx_field:3 smoothness:0 speed:0]; }
+ (SCNPhysicsField *)noiseFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed { return [self scnx_field:4 smoothness:smoothness speed:speed]; }
+ (SCNPhysicsField *)turbulenceFieldWithSmoothness:(CGFloat)smoothness animationSpeed:(CGFloat)speed { return [self scnx_field:5 smoothness:smoothness speed:speed]; }
+ (SCNPhysicsField *)springField { return [self scnx_field:6 smoothness:0 speed:0]; }
+ (SCNPhysicsField *)electricField { return [self scnx_field:7 smoothness:0 speed:0]; }
+ (SCNPhysicsField *)magneticField { return [self scnx_field:8 smoothness:0 speed:0]; }
+ (SCNPhysicsField *)customFieldWithEvaluationBlock:(SCNFieldForceEvaluator)block {
    SCNPhysicsField *field = [self scnx_field:9 smoothness:0 speed:0];
    field->_scnx_evaluator = [block copy];
    return field;
}
static void CopyKind(SCNPhysicsField *from, SCNPhysicsField *to) {
    to->_scnx_kind = from->_scnx_kind;
    to->_scnx_smoothness = from->_scnx_smoothness;
    to->_scnx_animationSpeed = from->_scnx_animationSpeed;
    to->_scnx_evaluator = from->_scnx_evaluator;
}
- (id)copyWithZone:(NSZone *)zone {
    SCNPhysicsField *copy = [[self class] new];
    SCNXCopyState(self, copy);
    CopyKind(self, copy);
    return copy;
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    SCNXEncodeState(self, coder);
    [coder encodeInteger:_scnx_kind forKey:@"kind"];
    [coder encodeDouble:_scnx_smoothness forKey:@"smoothness"];
    [coder encodeDouble:_scnx_animationSpeed forKey:@"animationSpeed"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        SCNXDecodeState(self, coder);
        _scnx_kind = [coder decodeIntegerForKey:@"kind"];
        _scnx_smoothness = [coder decodeDoubleForKey:@"smoothness"];
        _scnx_animationSpeed = [coder decodeDoubleForKey:@"animationSpeed"];
    }
    return self;
}
@end

// MARK: The world

@implementation SCNPhysicsWorld {
    NSMutableArray<SCNPhysicsBehavior *> *_behaviors;
}
- (instancetype)init {
    if ((self = [super init])) {
        _gravity = (SCNVector3){0, -9.8, 0};
        _speed = 1;
        _timeStep = 1.0 / 60;
        _behaviors = [NSMutableArray new];
    }
    return self;
}
- (void)addBehavior:(SCNPhysicsBehavior *)behavior { if (behavior) [_behaviors addObject:behavior]; }
- (void)removeBehavior:(SCNPhysicsBehavior *)behavior { [_behaviors removeObject:behavior]; }
- (void)removeAllBehaviors { [_behaviors removeAllObjects]; }
- (NSArray<SCNPhysicsBehavior *> *)allBehaviors { return [_behaviors copy]; }
- (id)scnx_stage { return _scnx_scene.scnx_stage; }
- (void)updateCollisionPairs { if (self.scnx_stage) SCNXStageSync(self.scnx_stage); }
- (NSArray<SCNHitTestResult *> *)rayTestWithSegmentFromPoint:(SCNVector3)origin toPoint:(SCNVector3)dest options:(NSDictionary *)options {
    id stage = self.scnx_stage;
    return stage ? SCNXWorldRayTest(stage, origin, dest, options) : @[];
}
- (NSArray<SCNPhysicsContact *> *)contactTestBetweenBody:(SCNPhysicsBody *)a andBody:(SCNPhysicsBody *)b options:(NSDictionary *)options {
    id stage = self.scnx_stage;
    return stage ? SCNXWorldContacts(stage, a, b, options) : @[];
}
- (NSArray<SCNPhysicsContact *> *)contactTestWithBody:(SCNPhysicsBody *)body options:(NSDictionary *)options {
    id stage = self.scnx_stage;
    return stage ? SCNXWorldContacts(stage, body, nil, options) : @[];
}
- (NSArray<SCNPhysicsContact *> *)convexSweepTestWithShape:(SCNPhysicsShape *)shape fromTransform:(SCNMatrix4)from toTransform:(SCNMatrix4)to options:(NSDictionary *)options {
    id stage = self.scnx_stage;
    return stage ? SCNXWorldSweep(stage, shape, from, to, options) : @[];
}
+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    SCNXEncodeState(self, coder);
    [coder encodeObject:_behaviors forKey:@"behaviors"];
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [self init])) {
        SCNXDecodeState(self, coder);
        [_behaviors addObjectsFromArray:[coder decodeArrayOfObjectsOfClass:[SCNPhysicsBehavior class] forKey:@"behaviors"] ?: @[]];
    }
    return self;
}
@end
