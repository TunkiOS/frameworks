// Nodes: where they are, what they hold, and the tree they make.
#import "Internal.h"

/// Which of the three ways a turn was given; the others are worked out from it.
typedef NS_ENUM(NSInteger, Turn) { TurnRotation, TurnOrientation, TurnEuler };

@implementation SCNNode {
    SCNXAnimator *_animator;
    NSMutableDictionary *_ownValues;
    NSMutableArray<SCNNode *> *_children;
    __weak SCNNode *_parent;
    SCNVector3 _position, _scale;
    SCNVector4 _turn;
    Turn _turnKind;
    SCNMatrix4 _pivot;
    NSMutableDictionary<NSString *, NSArray *> *_actions;
    NSMutableArray<SCNParticleSystem *> *_systems;
    NSMutableArray<SCNAudioPlayer *> *_players;
    BOOL _hasBounds;
    SCNVector3 _boundsMin, _boundsMax;
    // Of a presentation node.
    SCNMatrix4 _shownWorld;
    BOOL _showsWorld;
    __unsafe_unretained id<SCNNodeRendererDelegate> _rendererDelegate;
    SCNNodeFocusBehavior _focusBehavior;
}
@synthesize rendererDelegate = _rendererDelegate;
- (SCNNodeFocusBehavior)focusBehavior { return _focusBehavior; }
- (void)setFocusBehavior:(SCNNodeFocusBehavior)behavior { _focusBehavior = behavior; }

- (instancetype)init {
    if ((self = [super init])) {
        _children = [NSMutableArray new];
        _scale = (SCNVector3){1, 1, 1};
        _pivot = SCNMatrix4Identity;
        _opacity = 1;
        _castsShadow = YES;
        _categoryBitMask = 1;
    }
    return self;
}
+ (instancetype)node { return [self new]; }
+ (SCNNode *)nodeWithGeometry:(SCNGeometry *)geometry {
    SCNNode *node = [self new];
    node.geometry = geometry;
    return node;
}

SCNX_ANIMATABLE
SCNX_OWN_KEYS

/// Only what's in a scene is animated.
- (void)scnx_change:(NSString *)key { if (SCNXAnimatesChanges() && !_scnx_model && self.scnx_owningScene) [[self scnx_animator:YES] willChangeKey:key]; }

// MARK: Transform

- (SCNVector3)position { return _position; }
- (void)setPosition:(SCNVector3)position { [self scnx_change:@"position"]; _position = position; }
- (SCNVector3)scale { return _scale; }
- (void)setScale:(SCNVector3)scale { [self scnx_change:@"scale"]; _scale = scale; }
- (void)setOpacity:(CGFloat)opacity { [self scnx_change:@"opacity"]; _opacity = opacity; }

- (SCNVector4)rotation {
    if (_turnKind == TurnRotation) return _turn;
    return SCNXAxisAngleFromQuaternion(self.orientation);
}
- (void)setRotation:(SCNVector4)rotation {
    [self scnx_change:@"orientation"];
    _turn = rotation;
    _turnKind = TurnRotation;
}
- (SCNQuaternion)orientation {
    if (_turnKind == TurnOrientation) return _turn;
    return _turnKind == TurnEuler ? SCNXQuaternionFromEuler((SCNVector3){_turn.x, _turn.y, _turn.z}) : SCNXQuaternionFromAxisAngle(_turn);
}
- (void)setOrientation:(SCNQuaternion)orientation {
    [self scnx_change:@"orientation"];
    _turn = orientation;
    _turnKind = TurnOrientation;
}
- (SCNVector3)eulerAngles {
    if (_turnKind == TurnEuler) return (SCNVector3){_turn.x, _turn.y, _turn.z};
    return SCNXEulerFromQuaternion(self.orientation);
}
- (void)setEulerAngles:(SCNVector3)angles {
    [self scnx_change:@"eulerAngles"];
    _turn = (SCNVector4){angles.x, angles.y, angles.z, 0};
    _turnKind = TurnEuler;
}

/// The whole placement as it was given.
- (NSArray *)scnx_state { return @[SCNXValue(_position), SCNXValue(_scale), SCNXValue(_turn), @(_turnKind)]; }
- (void)setScnx_state:(NSArray *)state {
    _position = [state[0] SCNVector3Value];
    _scale = [state[1] SCNVector3Value];
    _turn = [state[2] SCNVector4Value];
    _turnKind = [state[3] integerValue];
}

- (SCNMatrix4)transform {
    SCNVector4 q = self.orientation;
    double length = sqrt(q.x * q.x + q.y * q.y + q.z * q.z + q.w * q.w);
    if (length > 0) q = (SCNVector4){q.x / length, q.y / length, q.z / length, q.w / length};
    double x = q.x, y = q.y, z = q.z, w = q.w;
    SCNMatrix4 m = SCNMatrix4Identity;
    m.m11 = (1 - 2 * (y * y + z * z)) * _scale.x; m.m12 = 2 * (x * y + z * w) * _scale.x; m.m13 = 2 * (x * z - y * w) * _scale.x;
    m.m21 = 2 * (x * y - z * w) * _scale.y; m.m22 = (1 - 2 * (x * x + z * z)) * _scale.y; m.m23 = 2 * (y * z + x * w) * _scale.y;
    m.m31 = 2 * (x * z + y * w) * _scale.z; m.m32 = 2 * (y * z - x * w) * _scale.z; m.m33 = (1 - 2 * (x * x + y * y)) * _scale.z;
    m.m41 = _position.x; m.m42 = _position.y; m.m43 = _position.z;
    return m;
}
- (void)setTransform:(SCNMatrix4)m {
    [self scnx_change:@"transform"];
    _position = (SCNVector3){m.m41, m.m42, m.m43};
    double sx = sqrt(m.m11 * m.m11 + m.m12 * m.m12 + m.m13 * m.m13), sy = sqrt(m.m21 * m.m21 + m.m22 * m.m22 + m.m23 * m.m23);
    double sz = sqrt(m.m31 * m.m31 + m.m32 * m.m32 + m.m33 * m.m33);
    double determinant = m.m11 * (m.m22 * m.m33 - m.m23 * m.m32) - m.m12 * (m.m21 * m.m33 - m.m23 * m.m31) + m.m13 * (m.m21 * m.m32 - m.m22 * m.m31);
    // QUIRK: a mirroring is shown as all three scales negative, whichever axis it is along. Observed on macOS 27 by
    // setting transform to a scale of (-1, 1, 1); pinned by the mirrored transform in Tests/main.swift.
    if (determinant < 0) { sx = -sx; sy = -sy; sz = -sz; }
    _scale = (SCNVector3){sx, sy, sz};
    SCNMatrix4 turn = SCNMatrix4Identity;
    if (sx != 0) { turn.m11 = m.m11 / sx; turn.m12 = m.m12 / sx; turn.m13 = m.m13 / sx; }
    if (sy != 0) { turn.m21 = m.m21 / sy; turn.m22 = m.m22 / sy; turn.m23 = m.m23 / sy; }
    if (sz != 0) { turn.m31 = m.m31 / sz; turn.m32 = m.m32 / sz; turn.m33 = m.m33 / sz; }
    _turn = SCNXAxisAngleFromQuaternion(SCNXQuaternionFromMatrix(turn));
    _turnKind = TurnRotation;
}

- (SCNMatrix4)pivot { return _pivot; }
- (void)setPivot:(SCNMatrix4)pivot { [self scnx_change:@"pivot"]; _pivot = pivot; }

/// From the node's space to its parent's: about the pivot.
- (SCNMatrix4)scnx_localTransform {
    return SCNMatrix4IsIdentity(_pivot) ? self.transform : SCNMatrix4Mult(SCNMatrix4Invert(_pivot), self.transform);
}
- (SCNMatrix4)worldTransform {
    if (_showsWorld) return _shownWorld;
    SCNMatrix4 world = self.scnx_localTransform;
    for (SCNNode *parent = self.parentNode; parent; parent = parent.parentNode) {
        if (parent->_showsWorld) return SCNMatrix4Mult(world, parent->_shownWorld);
        world = SCNMatrix4Mult(world, parent.scnx_localTransform);
    }
    return world;
}
- (void)setWorldTransform:(SCNMatrix4)world {
    SCNNode *parent = self.parentNode;
    SCNMatrix4 local = parent ? SCNMatrix4Mult(world, SCNMatrix4Invert(parent.worldTransform)) : world;
    self.transform = SCNMatrix4Mult(_pivot, local);
}
- (SCNVector3)worldPosition { SCNMatrix4 m = self.worldTransform; return (SCNVector3){m.m41, m.m42, m.m43}; }
- (void)setWorldPosition:(SCNVector3)position {
    SCNNode *parent = self.parentNode;
    self.position = parent ? SCNXTransformPoint(SCNMatrix4Invert(parent.worldTransform), position) : position;
}
static SCNVector4 WorldTurn(SCNNode *node) {
    if (!node) return (SCNVector4){0, 0, 0, 1};
    SCNNode *probe = [SCNNode node];
    SCNXSetShowing(YES);
    probe.transform = node.worldTransform;
    SCNXSetShowing(NO);
    return probe.orientation;
}
- (SCNQuaternion)worldOrientation { return WorldTurn(self); }
- (void)setWorldOrientation:(SCNQuaternion)orientation {
    SCNVector4 parent = WorldTurn(self.parentNode);
    self.orientation = SCNXQuaternionThen(orientation, (SCNVector4){-parent.x, -parent.y, -parent.z, parent.w});
}

static SCNMatrix4 World(SCNNode *node) { return node ? node.worldTransform : SCNMatrix4Identity; }
static SCNMatrix4 Between(SCNNode *from, SCNNode *to) { return SCNMatrix4Mult(World(from), SCNMatrix4Invert(World(to))); }
- (SCNVector3)convertPosition:(SCNVector3)p toNode:(SCNNode *)node { return SCNXTransformPoint(Between(self, node), p); }
- (SCNVector3)convertPosition:(SCNVector3)p fromNode:(SCNNode *)node { return SCNXTransformPoint(Between(node, self), p); }
- (SCNVector3)convertVector:(SCNVector3)v toNode:(SCNNode *)node { return SCNXTransformVector(Between(self, node), v); }
- (SCNVector3)convertVector:(SCNVector3)v fromNode:(SCNNode *)node { return SCNXTransformVector(Between(node, self), v); }
- (SCNMatrix4)convertTransform:(SCNMatrix4)t toNode:(SCNNode *)node { return SCNMatrix4Mult(t, Between(self, node)); }
- (SCNMatrix4)convertTransform:(SCNMatrix4)t fromNode:(SCNNode *)node { return SCNMatrix4Mult(t, Between(node, self)); }

// MARK: Directions

+ (SCNVector3)localUp { return (SCNVector3){0, 1, 0}; }
+ (SCNVector3)localRight { return (SCNVector3){1, 0, 0}; }
+ (SCNVector3)localFront { return (SCNVector3){0, 0, -1}; }
static SCNVector3 Direction(SCNNode *node, SCNVector3 local) {
    SCNVector3 v = SCNXTransformVector(node.worldTransform, local);
    double length = sqrt(v.x * v.x + v.y * v.y + v.z * v.z);
    return length > 0 ? (SCNVector3){v.x / length, v.y / length, v.z / length} : v;
}
- (SCNVector3)worldUp { return Direction(self, SCNNode.localUp); }
- (SCNVector3)worldRight { return Direction(self, SCNNode.localRight); }
- (SCNVector3)worldFront { return Direction(self, SCNNode.localFront); }
- (void)lookAt:(SCNVector3)target { [self lookAt:target up:SCNNode.localUp localFront:SCNNode.localFront]; }
- (void)lookAt:(SCNVector3)target up:(SCNVector3)up localFront:(SCNVector3)front {
    SCNVector3 here = self.worldPosition;
    self.worldOrientation = SCNXQuaternionLooking((SCNVector3){target.x - here.x, target.y - here.y, target.z - here.z}, up, front);
}
- (void)localTranslateBy:(SCNVector3)by {
    SCNVector3 moved = SCNXRotate(by, self.orientation);
    self.position = (SCNVector3){_position.x + moved.x, _position.y + moved.y, _position.z + moved.z};
}
- (void)localRotateBy:(SCNQuaternion)rotation { self.orientation = SCNXQuaternionThen(rotation, self.orientation); }
- (void)rotateBy:(SCNQuaternion)rotation aroundTarget:(SCNVector3)target {
    SCNVector3 here = self.worldPosition;
    SCNVector3 away = SCNXRotate((SCNVector3){here.x - target.x, here.y - target.y, here.z - target.z}, rotation);
    SCNVector4 turned = SCNXQuaternionThen(self.worldOrientation, rotation);
    self.worldPosition = (SCNVector3){target.x + away.x, target.y + away.y, target.z + away.z};
    self.worldOrientation = turned;
}

// MARK: Simd

#define TO3(v) ({ SCNVector3 _v = (v); simd_make_float3((float)_v.x, (float)_v.y, (float)_v.z); })
#define FROM3(v) ({ simd_float3 _v = (v); (SCNVector3){_v.x, _v.y, _v.z}; })
#define TOQ(v) ({ SCNVector4 _v = (v); simd_quaternion((float)_v.x, (float)_v.y, (float)_v.z, (float)_v.w); })
#define FROMQ(q) ({ simd_float4 _v = (q).vector; (SCNVector4){_v.x, _v.y, _v.z, _v.w}; })
#define VECTOR(name, setter, plain, plainSetter) \
- (simd_float3)name { return TO3(self.plain); } \
- (void)setter:(simd_float3)v { [self plainSetter:FROM3(v)]; }
#define TURN(name, setter, plain, plainSetter) \
- (simd_quatf)name { return TOQ(self.plain); } \
- (void)setter:(simd_quatf)q { [self plainSetter:FROMQ(q)]; }
#define MATRIX(name, setter, plain, plainSetter) \
- (simd_float4x4)name { return SCNXMatrixToSimd(self.plain); } \
- (void)setter:(simd_float4x4)m { [self plainSetter:SCNXMatrixFromSimd(m)]; }
VECTOR(simdPosition, setSimdPosition, position, setPosition)
VECTOR(simdEulerAngles, setSimdEulerAngles, eulerAngles, setEulerAngles)
VECTOR(simdScale, setSimdScale, scale, setScale)
VECTOR(simdWorldPosition, setSimdWorldPosition, worldPosition, setWorldPosition)
TURN(simdOrientation, setSimdOrientation, orientation, setOrientation)
TURN(simdWorldOrientation, setSimdWorldOrientation, worldOrientation, setWorldOrientation)
MATRIX(simdTransform, setSimdTransform, transform, setTransform)
MATRIX(simdPivot, setSimdPivot, pivot, setPivot)
MATRIX(simdWorldTransform, setSimdWorldTransform, worldTransform, setWorldTransform)
- (simd_float4)simdRotation { SCNVector4 r = self.rotation; return simd_make_float4((float)r.x, (float)r.y, (float)r.z, (float)r.w); }
- (void)setSimdRotation:(simd_float4)r { self.rotation = (SCNVector4){r.x, r.y, r.z, r.w}; }
- (simd_float3)simdConvertPosition:(simd_float3)p toNode:(SCNNode *)node { return TO3([self convertPosition:FROM3(p) toNode:node]); }
- (simd_float3)simdConvertPosition:(simd_float3)p fromNode:(SCNNode *)node { return TO3([self convertPosition:FROM3(p) fromNode:node]); }
- (simd_float3)simdConvertVector:(simd_float3)v toNode:(SCNNode *)node { return TO3([self convertVector:FROM3(v) toNode:node]); }
- (simd_float3)simdConvertVector:(simd_float3)v fromNode:(SCNNode *)node { return TO3([self convertVector:FROM3(v) fromNode:node]); }
- (simd_float4x4)simdConvertTransform:(simd_float4x4)t toNode:(SCNNode *)node { return SCNXMatrixToSimd([self convertTransform:SCNXMatrixFromSimd(t) toNode:node]); }
- (simd_float4x4)simdConvertTransform:(simd_float4x4)t fromNode:(SCNNode *)node { return SCNXMatrixToSimd([self convertTransform:SCNXMatrixFromSimd(t) fromNode:node]); }
+ (simd_float3)simdLocalUp { return TO3(self.localUp); }
+ (simd_float3)simdLocalRight { return TO3(self.localRight); }
+ (simd_float3)simdLocalFront { return TO3(self.localFront); }
- (simd_float3)simdWorldUp { return TO3(self.worldUp); }
- (simd_float3)simdWorldRight { return TO3(self.worldRight); }
- (simd_float3)simdWorldFront { return TO3(self.worldFront); }
- (void)simdLookAt:(simd_float3)target { [self lookAt:FROM3(target)]; }
- (void)simdLookAt:(simd_float3)target up:(simd_float3)up localFront:(simd_float3)front { [self lookAt:FROM3(target) up:FROM3(up) localFront:FROM3(front)]; }
- (void)simdLocalTranslateBy:(simd_float3)by { [self localTranslateBy:FROM3(by)]; }
- (void)simdLocalRotateBy:(simd_quatf)rotation { [self localRotateBy:FROMQ(rotation)]; }
- (void)simdRotateBy:(simd_quatf)rotation aroundTarget:(simd_float3)target { [self rotateBy:FROMQ(rotation) aroundTarget:FROM3(target)]; }

// MARK: Tree

- (SCNNode *)parentNode { return _scnx_model ? _scnx_model.parentNode.presentationNode : _parent; }
- (void)scnx_setParent:(SCNNode *)parent { _parent = parent; }
- (NSArray<SCNNode *> *)childNodes {
    if (!_scnx_model) return [_children copy];
    NSMutableArray *shown = [NSMutableArray array];
    for (SCNNode *child in _scnx_model.childNodes) [shown addObject:child.presentationNode];
    return shown;
}
- (SCNScene *)scnx_owningScene {
    SCNNode *node = _scnx_model ?: self;
    while (node->_parent) node = node->_parent;
    return node.scnx_scene;
}
- (void)addChildNode:(SCNNode *)child {
    if (!child) return;
    [child removeFromParentNode];
    [self insertChildNode:child atIndex:_children.count];
}
- (void)insertChildNode:(SCNNode *)child atIndex:(NSUInteger)index {
    if (!child) return;
    for (SCNNode *node = self; node; node = node->_parent) {
        if (node == child) [NSException raise:NSInvalidArgumentException format:@"%@ can't be a child of itself or of a node under it", child];
    }
    NSUInteger count = _children.count - (child->_parent == self ? 1 : 0);
    if (index > count) [NSException raise:NSRangeException format:@"Child index %lu is past the %lu children", (unsigned long)index, (unsigned long)count];
    [child removeFromParentNode];
    [_children insertObject:child atIndex:index];
    child->_parent = self;
}
- (void)removeFromParentNode {
    SCNNode *parent = _parent;
    if (!parent) return;
    SCNNode *keep = self;
    _parent = nil;
    [parent->_children removeObjectIdenticalTo:keep];
}
- (void)replaceChildNode:(SCNNode *)old with:(SCNNode *)new {
    NSUInteger index = [_children indexOfObjectIdenticalTo:old];
    if (index == NSNotFound || old == new) return;
    if (new && new->_parent == self && [_children indexOfObjectIdenticalTo:new] < index) index--;
    [new removeFromParentNode];
    [old removeFromParentNode];
    if (new) [self insertChildNode:new atIndex:index];
}
- (SCNNode *)childNodeWithName:(NSString *)name recursively:(BOOL)recursively {
    for (SCNNode *child in self.childNodes) if ([child.name isEqualToString:name]) return child;
    if (recursively) for (SCNNode *child in self.childNodes) {
        SCNNode *found = [child childNodeWithName:name recursively:YES];
        if (found) return found;
    }
    return nil;
}
static BOOL Visit(SCNNode *node, void (NS_NOESCAPE ^block)(SCNNode *, BOOL *)) {
    BOOL stop = NO;
    block(node, &stop);
    if (stop) return NO;
    for (SCNNode *child in node.childNodes) if (!Visit(child, block)) return NO;
    return YES;
}
- (void)enumerateHierarchyUsingBlock:(NS_NOESCAPE void (^)(SCNNode *, BOOL *))block { Visit(self, block); }
- (void)enumerateChildNodesUsingBlock:(NS_NOESCAPE void (^)(SCNNode *, BOOL *))block {
    for (SCNNode *child in self.childNodes) if (!Visit(child, block)) return;
}
- (NSArray<SCNNode *> *)childNodesPassingTest:(NS_NOESCAPE BOOL (^)(SCNNode *, BOOL *))predicate {
    NSMutableArray *found = [NSMutableArray array];
    [self enumerateChildNodesUsingBlock:^(SCNNode *child, BOOL *stop) { if (predicate(child, stop)) [found addObject:child]; }];
    return found;
}

// MARK: Copies

- (id)copyWithZone:(NSZone *)zone {
    SCNNode *copy = [[self class] new];
    SCNXSetShowing(YES);
    SCNXCopyState(self, copy);
    copy->_position = _position;
    copy->_scale = _scale;
    copy->_turn = _turn;
    copy->_turnKind = _turnKind;
    copy->_pivot = _pivot;
    copy->_physicsBody = [_physicsBody copy];
    copy->_physicsField = [_physicsField copy];
    copy->_hasBounds = _hasBounds;
    copy->_boundsMin = _boundsMin;
    copy->_boundsMax = _boundsMax;
    copy->_ownValues = [_ownValues mutableCopy];
    copy->_systems = [_systems mutableCopy];
    for (NSString *key in _animator.keys) [copy addAnimationPlayer:[[_animator playerForKey:key] copy] forKey:key];
    SCNXSetShowing(NO);
    return copy;
}
- (instancetype)clone {
    SCNNode *copy = [self copy];
    for (SCNNode *child in _children) [copy addChildNode:[child clone]];
    // A skeleton that was copied with its skin moves the copy, not the first one.
    SCNSkinner *skinner = _skinner;
    if (skinner) {
        NSMutableArray *bones = [NSMutableArray array];
        for (SCNNode *bone in skinner.bones) {
            SCNNode *found = bone.name ? [copy childNodeWithName:bone.name recursively:YES] : nil;
            [bones addObject:found ?: bone];
        }
        copy.skinner = [SCNSkinner skinnerWithBaseGeometry:skinner.baseGeometry bones:bones boneInverseBindTransforms:skinner.boneInverseBindTransforms
                                               boneWeights:skinner.boneWeights boneIndices:skinner.boneIndices];
        copy.skinner.baseGeometryBindTransform = skinner.baseGeometryBindTransform;
    }
    return copy;
}
/// One geometry of the whole tree, a part for each of the tree's.
- (instancetype)flattenedClone {
    SCNNode *flat = [[self class] new];
    flat.name = _name;
    flat.transform = self.transform;
    flat.pivot = _pivot;
    NSMutableData *points = [NSMutableData data], *normals = [NSMutableData data], *places = [NSMutableData data];
    NSMutableArray *elements = [NSMutableArray array], *materials = [NSMutableArray array];
    __block NSInteger base = 0;
    SCNMatrix4 toSelf = SCNMatrix4Invert(self.worldTransform);
    SCNXWalk(self, ^BOOL(SCNNode *node) {
        if (node.hidden) return NO;
        SCNGeometry *geometry = node.geometry;
        SCNGeometrySource *vertices = [geometry geometrySourcesForSemantic:SCNGeometrySourceSemanticVertex].firstObject;
        if (!vertices) return YES;
        SCNMatrix4 m = SCNMatrix4Mult(node.worldTransform, toSelf), n = m;
        n.m41 = n.m42 = n.m43 = 0;
        SCNMatrix4 inverse = SCNMatrix4Invert(n);
        SCNGeometrySource *normal = [geometry geometrySourcesForSemantic:SCNGeometrySourceSemanticNormal].firstObject;
        SCNGeometrySource *place = [geometry geometrySourcesForSemantic:SCNGeometrySourceSemanticTexcoord].firstObject;
        for (NSInteger i = 0; i < vertices.vectorCount; i++) {
            float v[4] = {0}, k[4] = {0, 0, 1}, t[4] = {0};
            #define TAKE(source, to, size) if (source && i < source.vectorCount && source.bytesPerComponent == 4) \
                [source.data getBytes:to range:NSMakeRange(source.dataOffset + i * source.dataStride, MIN(size, source.componentsPerVector) * 4)]
            TAKE(vertices, v, 3);
            TAKE(normal, k, 3);
            TAKE(place, t, 2);
            SCNVector3 p = SCNXTransformPoint(m, (SCNVector3){v[0], v[1], v[2]});
            SCNVector3 d = {k[0] * inverse.m11 + k[1] * inverse.m12 + k[2] * inverse.m13, k[0] * inverse.m21 + k[1] * inverse.m22 + k[2] * inverse.m23,
                            k[0] * inverse.m31 + k[1] * inverse.m32 + k[2] * inverse.m33};
            double length = sqrt(d.x * d.x + d.y * d.y + d.z * d.z) ?: 1;
            float moved[3] = {(float)p.x, (float)p.y, (float)p.z}, turned[3] = {(float)(d.x / length), (float)(d.y / length), (float)(d.z / length)};
            [points appendBytes:moved length:12];
            [normals appendBytes:turned length:12];
            [places appendBytes:t length:8];
        }
        for (NSInteger e = 0; e < geometry.geometryElementCount; e++) {
            SCNGeometryElement *element = [geometry geometryElementAtIndex:e];
            NSUInteger size = element.bytesPerIndex, count = size ? element.data.length / size : 0;
            NSMutableData *indices = [NSMutableData dataWithLength:count * 4];
            uint32_t *to = indices.mutableBytes;
            const uint8_t *from = element.data.bytes;
            NSUInteger sizes = element.primitiveType == SCNGeometryPrimitiveTypePolygon ? element.primitiveCount : 0;
            for (NSUInteger i = 0; i < count; i++) {
                uint32_t index = 0;
                memcpy(&index, from + i * size, MIN(size, 4));
                to[i] = index + (i < sizes ? 0 : (uint32_t)base);
            }
            [elements addObject:[SCNGeometryElement geometryElementWithData:indices primitiveType:element.primitiveType primitiveCount:element.primitiveCount bytesPerIndex:4]];
            NSArray *own = geometry.materials;
            [materials addObject:own.count ? own[e % own.count] : [SCNMaterial material]];
        }
        base += vertices.vectorCount;
        return YES;
    });
    if (!base) return flat;
    #define SOURCE(bytes, kind, size) [SCNGeometrySource geometrySourceWithData:bytes semantic:kind vectorCount:base floatComponents:YES \
        componentsPerVector:size bytesPerComponent:4 dataOffset:0 dataStride:size * 4]
    flat.geometry = [SCNGeometry geometryWithSources:@[SOURCE(points, SCNGeometrySourceSemanticVertex, 3), SOURCE(normals, SCNGeometrySourceSemanticNormal, 3),
                                                       SOURCE(places, SCNGeometrySourceSemanticTexcoord, 2)] elements:elements];
    flat.geometry.materials = materials;
    return flat;
}

+ (BOOL)supportsSecureCoding { return YES; }
- (void)encodeWithCoder:(NSCoder *)coder {
    SCNXEncodeState(self, coder);
    SCNVector4 turn = _turn;
    double numbers[] = {_position.x, _position.y, _position.z, _scale.x, _scale.y, _scale.z, turn.x, turn.y, turn.z, turn.w, _turnKind};
    [coder encodeBytes:(const uint8_t *)numbers length:sizeof(numbers) forKey:@"placement"];
    if (!SCNMatrix4IsIdentity(_pivot)) [coder encodeBytes:(const uint8_t *)&_pivot length:sizeof(_pivot) forKey:@"pivotTransform"];
    if (_hasBounds) {
        SCNVector3 bounds[] = {_boundsMin, _boundsMax};
        [coder encodeBytes:(const uint8_t *)bounds length:sizeof(bounds) forKey:@"bounds"];
    }
    [coder encodeObject:_children forKey:@"children"];
    if (_systems.count) [coder encodeObject:_systems forKey:@"systems"];
    if (_animator.keys.count) {
        NSMutableDictionary *players = [NSMutableDictionary dictionary];
        for (NSString *key in _animator.keys) players[key] = [_animator playerForKey:key];
        [coder encodeObject:players forKey:@"players"];
    }
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    SCNXDecodeState(self, coder);
    NSUInteger length = 0;
    const double *numbers = (const double *)[coder decodeBytesForKey:@"placement" returnedLength:&length];
    if (numbers && length == 11 * sizeof(double)) {
        _position = (SCNVector3){numbers[0], numbers[1], numbers[2]};
        _scale = (SCNVector3){numbers[3], numbers[4], numbers[5]};
        _turn = (SCNVector4){numbers[6], numbers[7], numbers[8], numbers[9]};
        _turnKind = numbers[10] == 1 ? TurnOrientation : numbers[10] == 2 ? TurnEuler : TurnRotation;
    }
    const uint8_t *bytes = [coder decodeBytesForKey:@"pivotTransform" returnedLength:&length];
    if (bytes && length == sizeof(_pivot)) memcpy(&_pivot, bytes, length);
    bytes = [coder decodeBytesForKey:@"bounds" returnedLength:&length];
    if (bytes && length == 2 * sizeof(SCNVector3)) {
        _hasBounds = YES;
        memcpy(&_boundsMin, bytes, sizeof(SCNVector3));
        memcpy(&_boundsMax, bytes + sizeof(SCNVector3), sizeof(SCNVector3));
    }
    for (SCNNode *child in [coder decodeArrayOfObjectsOfClass:[SCNNode class] forKey:@"children"]) [self addChildNode:child];
    _systems = [[coder decodeArrayOfObjectsOfClass:[SCNParticleSystem class] forKey:@"systems"] mutableCopy];
    NSDictionary *players = [coder decodeDictionaryWithKeysOfClass:[NSString class] objectsOfClass:[SCNAnimationPlayer class] forKey:@"players"];
    for (NSString *key in players) [self addAnimationPlayer:players[key] forKey:key];
    return self;
}

// MARK: Bounds

- (BOOL)scnx_bounds:(SCNVector3 *)low max:(SCNVector3 *)high {
    if (_hasBounds) {
        *low = _boundsMin;
        *high = _boundsMax;
        return YES;
    }
    BOOL found = _geometry && [_geometry getBoundingBoxMin:low max:high];
    for (SCNNode *child in self.childNodes) {
        SCNVector3 a, b;
        if (![child scnx_bounds:&a max:&b]) continue;
        SCNMatrix4 m = child.scnx_localTransform;
        for (int i = 0; i < 8; i++) {
            SCNVector3 p = SCNXTransformPoint(m, (SCNVector3){i & 1 ? b.x : a.x, i & 2 ? b.y : a.y, i & 4 ? b.z : a.z});
            if (!found) { *low = *high = p; found = YES; }
            *low = (SCNVector3){MIN(low->x, p.x), MIN(low->y, p.y), MIN(low->z, p.z)};
            *high = (SCNVector3){MAX(high->x, p.x), MAX(high->y, p.y), MAX(high->z, p.z)};
        }
    }
    return found;
}
- (BOOL)getBoundingBoxMin:(SCNVector3 *)min max:(SCNVector3 *)max {
    SCNVector3 low = SCNVector3Zero, high = SCNVector3Zero;
    BOOL found = [_scnx_model ?: self scnx_bounds:&low max:&high];
    if (min) *min = low;
    if (max) *max = high;
    return found;
}
- (void)setBoundingBoxMin:(SCNVector3 *)min max:(SCNVector3 *)max {
    _hasBounds = min && max;
    if (!_hasBounds) return;
    _boundsMin = *min;
    _boundsMax = *max;
}
/// The ball around the geometry and those below, each a ball itself.
- (BOOL)scnx_ball:(SCNVector3 *)center radius:(CGFloat *)radius {
    if (_hasBounds) {
        *center = (SCNVector3){(_boundsMin.x + _boundsMax.x) / 2, (_boundsMin.y + _boundsMax.y) / 2, (_boundsMin.z + _boundsMax.z) / 2};
        *radius = sqrt(pow(_boundsMax.x - _boundsMin.x, 2) + pow(_boundsMax.y - _boundsMin.y, 2) + pow(_boundsMax.z - _boundsMin.z, 2)) / 2;
        return YES;
    }
    BOOL found = _geometry && [_geometry getBoundingSphereCenter:center radius:radius];
    for (SCNNode *child in self.childNodes) {
        SCNVector3 other;
        CGFloat size;
        if (![child scnx_ball:&other radius:&size]) continue;
        SCNMatrix4 m = child.scnx_localTransform;
        other = SCNXTransformPoint(m, other);
        size *= sqrt(MAX(MAX(m.m11 * m.m11 + m.m12 * m.m12 + m.m13 * m.m13, m.m21 * m.m21 + m.m22 * m.m22 + m.m23 * m.m23),
                         m.m31 * m.m31 + m.m32 * m.m32 + m.m33 * m.m33));
        SCNVector3 way = {other.x - center->x, other.y - center->y, other.z - center->z};
        CGFloat apart = sqrt(way.x * way.x + way.y * way.y + way.z * way.z);
        if (!found || apart + *radius <= size) {
            *center = other;
            *radius = size;
            found = YES;
        } else if (apart + size > *radius) {
            CGFloat both = (apart + size + *radius) / 2, along = (both - *radius) / apart;
            *center = (SCNVector3){center->x + way.x * along, center->y + way.y * along, center->z + way.z * along};
            *radius = both;
        }
    }
    return found;
}
- (BOOL)getBoundingSphereCenter:(SCNVector3 *)center radius:(CGFloat *)radius {
    SCNVector3 middle = SCNVector3Zero;
    CGFloat size = 0;
    BOOL found = [_scnx_model ?: self scnx_ball:&middle radius:&size];
    if (center) *center = middle;
    if (radius) *radius = size;
    return found;
}

// MARK: Presentation

- (SCNNode *)presentationNode {
    if (_scnx_model) return self;
    SCNNode *shown = [SCNNode new];
    SCNXSetShowing(YES);
    SCNXCopyState(self, shown);
    shown->_scnx_model = self;
    shown->_position = _position;
    shown->_scale = _scale;
    shown->_turn = _turn;
    shown->_turnKind = _turnKind;
    shown->_pivot = _pivot;
    SCNMatrix4 local, world;
    if (SCNXShownTransform(self, &local, &world)) {
        shown->_showsWorld = YES;
        shown->_shownWorld = world;
        // The same place keeps the numbers it was given in.
        SCNMatrix4 own = self.transform;
        BOOL moved = NO;
        for (int i = 0; i < 16; i++) moved |= fabs((&own.m11)[i] - (&local.m11)[i]) > 1e-5 * MAX(1, fabs((&own.m11)[i]));
        if (moved) shown.transform = local;
    }
    for (NSString *key in @[@"position", @"scale", @"rotation", @"orientation", @"eulerAngles", @"opacity"]) {
        id value = [_animator shownValueForKey:key];
        if (value) [shown setValue:value forKey:key];
    }
    SCNXSetShowing(NO);
    return shown;
}

// MARK: Actions

- (void)runAction:(SCNAction *)action { [self runAction:action forKey:nil completionHandler:nil]; }
- (void)runAction:(SCNAction *)action completionHandler:(void (^)(void))block { [self runAction:action forKey:nil completionHandler:block]; }
- (void)runAction:(SCNAction *)action forKey:(NSString *)key { [self runAction:action forKey:key completionHandler:nil]; }
- (void)runAction:(SCNAction *)action forKey:(NSString *)key completionHandler:(void (^)(void))block {
    if (!action) return;
    if (!_actions) _actions = [NSMutableDictionary new];
    SCNAction *copy = [action copy];
    // An action without a key gets one no program can ask for.
    _actions[key ?: [@"\0" stringByAppendingString:NSUUID.UUID.UUIDString]] = @[copy, SCNXActionStart(copy.scnx_model), block ? [block copy] : NSNull.null, @(CACurrentMediaTime()), [NSMutableSet set]];
}
- (BOOL)hasActions { return _actions.count > 0; }
- (SCNAction *)actionForKey:(NSString *)key { return _actions[key][0]; }
- (void)removeActionForKey:(NSString *)key { if (key) [_actions removeObjectForKey:key]; }
- (void)removeAllActions { [_actions removeAllObjects]; }
- (NSArray<NSString *> *)actionKeys {
    if (!_actions.count) return (id _Nonnull)nil;
    NSMutableArray *keys = [NSMutableArray array];
    for (NSString *key in _actions) if (![key hasPrefix:@"\0"]) [keys addObject:key];
    return keys;
}
- (void)scnx_advanceActions:(NSTimeInterval)delta {
    if (!_actions.count) return;
    NSArray *keys = [_actions.allKeys sortedArrayUsingComparator:^(NSString *a, NSString *b) { return [self->_actions[a][3] compare:self->_actions[b][3]]; }];
    for (NSString *key in keys) {
        NSArray *entry = _actions[key];
        if (!entry) continue;
        // An action's time starts at the first frame it's in, whenever before that it was given to the node.
        NSMutableSet *begun = entry[4];
        BOOL over = SCNXActionAdvance(entry[1], self, begun.count ? delta : 0);
        [begun addObject:@YES];
        if (!over) continue;
        // The action may have been taken off, or another run under its key, by what it did.
        if (_actions[key] == entry) [_actions removeObjectForKey:key];
        if (entry[2] != NSNull.null) ((void (^)(void))entry[2])();
    }
}

// MARK: Particles, sound, queries

- (void)addParticleSystem:(SCNParticleSystem *)system {
    if (!system) return;
    if (!_systems) _systems = [NSMutableArray new];
    if (![_systems containsObject:system]) [_systems addObject:system];
}
- (void)removeParticleSystem:(SCNParticleSystem *)system { [_systems removeObject:system]; }
- (void)removeAllParticleSystems { [_systems removeAllObjects]; }
- (NSArray<SCNParticleSystem *> *)particleSystems { return _systems.count ? [_systems copy] : nil; }

- (void)addAudioPlayer:(SCNAudioPlayer *)player {
    if (!player) return;
    if (!_players) _players = [NSMutableArray new];
    [_players addObject:player];
    [player scnx_playOn:self engine:nil];
}
- (void)removeAudioPlayer:(SCNAudioPlayer *)player {
    if (![_players containsObject:player]) return;
    [player scnx_stop];
    [_players removeObject:player];
}
- (void)removeAllAudioPlayers { for (SCNAudioPlayer *player in [_players copy]) [self removeAudioPlayer:player]; }
- (NSArray<SCNAudioPlayer *> *)audioPlayers { return [_players copy] ?: @[]; }

- (NSArray<SCNHitTestResult *> *)hitTestWithSegmentFromPoint:(SCNVector3)a toPoint:(SCNVector3)b options:(NSDictionary<NSString *, id> *)options {
    SCNScene *scene = self.scnx_owningScene;
    id stage = scene.scnx_stage;
    if (!stage) {
        SCNNode *root = _scnx_model ?: self;
        while (root->_parent) root = root->_parent;
        SCNScene *own = [SCNScene scene];
        own.scnx_root = root;
        stage = own.scnx_stage;
    }
    SCNXStageSync(stage);
    SCNMatrix4 world = self.worldTransform;
    return SCNXStageHitTest(stage, _scnx_model ?: self, SCNXTransformPoint(world, a), SCNXTransformPoint(world, b), options);
}

- (void)setPhysicsBody:(SCNPhysicsBody *)body {
    _physicsBody = body;
    body.scnx_node = self;
}

- (NSString *)description {
    NSMutableString *text = [NSMutableString stringWithFormat:@"<%@: %p", self.class, self];
    if (_name) [text appendFormat:@" '%@'", _name];
    if (!SCNVector3EqualToVector3(_position, SCNVector3Zero)) [text appendFormat:@" pos(%f %f %f)", _position.x, _position.y, _position.z];
    if (_light) [text appendFormat:@" | light=%@", _light];
    if (_camera) [text appendFormat:@" | camera=%@", _camera];
    if (_geometry) [text appendFormat:@" | geometry=%@", _geometry];
    NSUInteger count = self.childNodes.count;
    [text appendFormat:count == 0 ? @" | no child>" : count == 1 ? @" | %lu child>" : @" | %lu children>", (unsigned long)count];
    return text;
}
@end
