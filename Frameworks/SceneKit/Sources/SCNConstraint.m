// Constraints: what a node's place depends on. The stage applies them.
#import "Internal.h"

@implementation SCNConstraint {
    SCNXAnimator *_animator;
}
- (instancetype)init {
    if ((self = [super init])) {
        _enabled = YES;
        _influenceFactor = 1;
        _incremental = YES;
    }
    return self;
}
SCNX_ANIMATABLE
SCNX_COPYING
SCNX_CODING
SCNX_ANIMATED(CGFloat, influenceFactor, setInfluenceFactor, @"influenceFactor")
@end

@implementation SCNLookAtConstraint
- (instancetype)init {
    if ((self = [super init])) {
        _localFront = (SCNVector3){0, 0, -1};
        _worldUp = (SCNVector3){0, 1, 0};
    }
    return self;
}
+ (instancetype)lookAtConstraintWithTarget:(SCNNode *)target {
    SCNLookAtConstraint *constraint = [self new];
    constraint->_target = target;
    return constraint;
}
@end

@implementation SCNBillboardConstraint
- (instancetype)init {
    if ((self = [super init])) _freeAxes = SCNBillboardAxisAll;
    return self;
}
+ (instancetype)billboardConstraint { return [self new]; }
@end

@implementation SCNTransformConstraint
- (instancetype)init {
    if ((self = [super init])) _scnx_block = ^(SCNNode *node, SCNMatrix4 transform) { return transform; };
    return self;
}
+ (instancetype)transformConstraintInWorldSpace:(BOOL)world withBlock:(SCNMatrix4 (^)(SCNNode *, SCNMatrix4))block {
    SCNTransformConstraint *constraint = [self new];
    constraint->_scnx_isWorld = world;
    constraint->_scnx_block = [block copy];
    return constraint;
}
+ (instancetype)positionConstraintInWorldSpace:(BOOL)world withBlock:(SCNVector3 (^)(SCNNode *, SCNVector3))block {
    return [self transformConstraintInWorldSpace:world withBlock:^(SCNNode *node, SCNMatrix4 m) {
        SCNVector3 moved = block(node, (SCNVector3){m.m41, m.m42, m.m43});
        m.m41 = moved.x;
        m.m42 = moved.y;
        m.m43 = moved.z;
        return m;
    }];
}
+ (instancetype)orientationConstraintInWorldSpace:(BOOL)world withBlock:(SCNQuaternion (^)(SCNNode *, SCNQuaternion))block {
    return [self transformConstraintInWorldSpace:world withBlock:^(SCNNode *node, SCNMatrix4 m) {
        SCNNode *place = [SCNNode node];
        place.transform = m;
        place.orientation = block(node, place.orientation);
        return place.transform;
    }];
}
- (id)copyWithZone:(NSZone *)zone {
    SCNTransformConstraint *copy = [super copyWithZone:zone];
    copy->_scnx_isWorld = _scnx_isWorld;
    copy->_scnx_block = _scnx_block;
    return copy;
}
@end

@implementation SCNIKConstraint {
    NSMapTable<SCNNode *, NSNumber *> *_limits;
}
+ (instancetype)inverseKinematicsConstraintWithChainRootNode:(SCNNode *)root { return [[self alloc] initWithChainRootNode:root]; }
- (instancetype)initWithChainRootNode:(SCNNode *)root {
    if ((self = [self init])) _chainRootNode = root;
    return self;
}
SCNX_ANIMATED(SCNVector3, targetPosition, setTargetPosition, @"targetPosition")
- (void)setMaxAllowedRotationAngle:(CGFloat)angle forJoint:(SCNNode *)node {
    if (!_limits) _limits = [NSMapTable weakToStrongObjectsMapTable];
    [_limits setObject:@(angle) forKey:node];
}
- (CGFloat)maxAllowedRotationAngleForJoint:(SCNNode *)node { NSNumber *limit = [_limits objectForKey:node]; return limit ? limit.doubleValue : 180; }
- (id)copyWithZone:(NSZone *)zone {
    SCNIKConstraint *copy = [super copyWithZone:zone];
    copy->_limits = [_limits copy];
    return copy;
}
@end

@implementation SCNDistanceConstraint
- (instancetype)init {
    if ((self = [super init])) _maximumDistance = FLT_MAX;
    return self;
}
+ (instancetype)distanceConstraintWithTarget:(SCNNode *)target {
    SCNDistanceConstraint *constraint = [self new];
    constraint->_target = target;
    return constraint;
}
@end

@implementation SCNReplicatorConstraint
- (instancetype)init {
    if ((self = [super init])) {
        _replicatesOrientation = _replicatesPosition = _replicatesScale = YES;
        _orientationOffset = (SCNVector4){0, 0, 0, 1};
        _scaleOffset = (SCNVector3){1, 1, 1};
    }
    return self;
}
+ (instancetype)replicatorConstraintWithTarget:(SCNNode *)target {
    SCNReplicatorConstraint *constraint = [self new];
    constraint->_target = target;
    return constraint;
}
@end

@implementation SCNAccelerationConstraint
- (instancetype)init {
    if ((self = [super init])) {
        _maximumLinearAcceleration = _maximumLinearVelocity = FLT_MAX;
        _damping = 0.1f;
    }
    return self;
}
+ (instancetype)accelerationConstraint { return [self new]; }
@end

@implementation SCNSliderConstraint
- (instancetype)init {
    if ((self = [super init])) _radius = 1;
    return self;
}
+ (instancetype)sliderConstraint { return [self new]; }
@end

@implementation SCNAvoidOccluderConstraint {
    __unsafe_unretained id<SCNAvoidOccluderConstraintDelegate> _delegate;
}
@synthesize delegate = _delegate;
- (instancetype)init {
    if ((self = [super init])) {
        _occluderCategoryBitMask = 1;
        _bias = 1e-5f;
    }
    return self;
}
+ (instancetype)avoidOccluderConstraintWithTarget:(SCNNode *)target {
    SCNAvoidOccluderConstraint *constraint = [self new];
    constraint->_target = target;
    return constraint;
}
@end
