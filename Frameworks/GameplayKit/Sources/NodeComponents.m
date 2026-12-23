#import "Internal.h"
#import <objc/runtime.h>

// The frameworks the headers build on.
#if TARGET_OS_OSX
__asm__(".linker_option \"-framework\", \"AppKit\"");
#else
__asm__(".linker_option \"-framework\", \"UIKit\"");
#endif
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"SceneKit\"");
__asm__(".linker_option \"-framework\", \"SpriteKit\"");

/// A weak reference, for objects that have no instance variable of ours.
HIDDEN @interface GKWeakEntity : NSObject
@property (weak) GKEntity *entity;
@end
@implementation GKWeakEntity
@end

static const char EntityKey;
static GKEntity *EntityOf(id node) { return ((GKWeakEntity *)objc_getAssociatedObject(node, &EntityKey)).entity; }
static void SetEntity(id node, GKEntity *entity) {
    GKWeakEntity *reference = [GKWeakEntity new];
    reference.entity = entity;
    objc_setAssociatedObject(node, &EntityKey, entity ? reference : nil, OBJC_ASSOCIATION_RETAIN);
}

@implementation SKNode (GameplayKitEntity)
- (GKEntity *)entity { return EntityOf(self); }
- (void)setEntity:(GKEntity *)entity { SetEntity(self, entity); }
@end

@implementation SKScene (GameplayKit)
@end

@implementation SCNNode (GameplayKit)
- (GKEntity *)entity { return EntityOf(self); }
- (void)setEntity:(GKEntity *)entity { SetEntity(self, entity); }
@end

@implementation SCNScene (GameplayKit)
@end

@implementation GKSKNodeComponent

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)componentWithNode:(SKNode *)node { return [[self alloc] initWithNode:node]; }
- (instancetype)initWithNode:(SKNode *)node {
    if ((self = [super init])) self.node = node;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _node = [coder decodeObjectOfClass:SKNode.class forKey:@"_node"];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_node forKey:@"_node"];
}
- (id)copyWithZone:(NSZone *)zone {
    GKSKNodeComponent *copy = [super copyWithZone:zone];
    copy->_node = _node;
    return copy;
}

// QUIRK: a node takes over the entity of its component at once, even if that is none. Seen on macOS 27.0; pinned by
// `nodeComponents` in the tests.
- (void)setNode:(SKNode *)node {
    if (self.entity && _node.entity == self.entity) _node.entity = nil;
    _node = node;
    node.entity = self.entity;
}
- (void)didAddToEntity { _node.entity = self.entity; }
- (void)willRemoveFromEntity { _node.entity = nil; }

- (void)agentWillUpdate:(GKAgent *)agent {
    CGPoint position = _node.position;
    if (!_node) return;
    if ([agent isKindOfClass:GKAgent2D.class]) {
        ((GKAgent2D *)agent).position = (vector_float2){position.x, position.y};
        ((GKAgent2D *)agent).rotation = _node.zRotation;
    } else if ([agent isKindOfClass:GKAgent3D.class]) {
        ((GKAgent3D *)agent).position = (vector_float3){position.x, position.y, _node.zPosition};
    }
}
- (void)agentDidUpdate:(GKAgent *)agent {
    if ([agent isKindOfClass:GKAgent2D.class]) {
        _node.position = CGPointMake(((GKAgent2D *)agent).position.x, ((GKAgent2D *)agent).position.y);
        _node.zRotation = ((GKAgent2D *)agent).rotation;
    } else if ([agent isKindOfClass:GKAgent3D.class]) {
        _node.position = CGPointMake(((GKAgent3D *)agent).position.x, ((GKAgent3D *)agent).position.y);
    }
}

@end

@implementation GKSCNNodeComponent

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)componentWithNode:(SCNNode *)node { return [[self alloc] initWithNode:node]; }
- (instancetype)initWithNode:(SCNNode *)node {
    if ((self = [super init])) _node = node;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _node = [coder decodeObjectOfClass:SCNNode.class forKey:@"_node"];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeObject:_node forKey:@"_node"];
}
- (id)copyWithZone:(NSZone *)zone {
    GKSCNNodeComponent *copy = [super copyWithZone:zone];
    copy->_node = _node;
    return copy;
}

- (void)didAddToEntity { _node.entity = self.entity; }
- (void)willRemoveFromEntity { _node.entity = nil; }

/// The way from the space of an agent, whose columns are forward, up and the side, to that of a node, which looks along -z.
static matrix_float3x3 NodeAxes(matrix_float3x3 agent) {
    vector_float3 forward = agent.columns[0], up = agent.columns[1];
    return (matrix_float3x3){{simd_cross(up, forward), up, forward}};
}
- (void)agentWillUpdate:(GKAgent *)agent {
    if (!_node) return;
    SCNVector3 position = _node.position;
    if ([agent isKindOfClass:GKAgent3D.class]) {
        ((GKAgent3D *)agent).position = (vector_float3){position.x, position.y, position.z};
        SCNQuaternion orientation = _node.orientation;
        matrix_float3x3 axes = simd_matrix3x3(simd_quaternion((float)orientation.x, (float)orientation.y, (float)orientation.z, (float)orientation.w));
        ((GKAgent3D *)agent).rotation = (matrix_float3x3){{axes.columns[2], axes.columns[1], axes.columns[0]}};
    } else if ([agent isKindOfClass:GKAgent2D.class]) {
        ((GKAgent2D *)agent).position = (vector_float2){position.x, position.y};
        ((GKAgent2D *)agent).rotation = _node.eulerAngles.z;
    }
}
- (void)agentDidUpdate:(GKAgent *)agent {
    if ([agent isKindOfClass:GKAgent3D.class]) {
        vector_float3 position = ((GKAgent3D *)agent).position;
        _node.position = SCNVector3Make(position.x, position.y, position.z);
        vector_float4 orientation = simd_quaternion(NodeAxes(((GKAgent3D *)agent).rotation)).vector;
        _node.orientation = SCNVector4Make(orientation.x, orientation.y, orientation.z, orientation.w);
    } else if ([agent isKindOfClass:GKAgent2D.class]) {
        vector_float2 position = ((GKAgent2D *)agent).position;
        _node.position = SCNVector3Make(position.x, position.y, 0);
        _node.eulerAngles = SCNVector3Make(0, 0, ((GKAgent2D *)agent).rotation);
    }
}

@end
