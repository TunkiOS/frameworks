#import "Internal.h"

// An agent on a plane moves on the ground of space: its y is the z there.
static vector_float3 Ground(vector_float2 point) { return (vector_float3){point.x, 0, point.y}; }

#pragma mark Agents

@implementation GKAgent

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)init {
    if ((self = [super init])) GKVehicleReset(&_vehicle);
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super initWithCoder:coder])) return nil;
    GKVehicleReset(&_vehicle);
    if ([coder containsValueForKey:@"mass"]) _vehicle.mass = [coder decodeFloatForKey:@"mass"];
    if ([coder containsValueForKey:@"radius"]) _vehicle.radius = [coder decodeFloatForKey:@"radius"];
    if ([coder containsValueForKey:@"maxAcceleration"]) _vehicle.maximumAcceleration = [coder decodeFloatForKey:@"maxAcceleration"];
    if ([coder containsValueForKey:@"maxSpeed"]) _vehicle.maximumSpeed = [coder decodeFloatForKey:@"maxSpeed"];
    _vehicle.speed = [coder decodeFloatForKey:@"speed"];
    _vehicle.position = (vector_float3){[coder decodeFloatForKey:@"positionX"], [coder decodeFloatForKey:@"positionY"], [coder decodeFloatForKey:@"positionZ"]};
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeFloat:_vehicle.mass forKey:@"mass"];
    [coder encodeFloat:_vehicle.radius forKey:@"radius"];
    [coder encodeFloat:_vehicle.maximumAcceleration forKey:@"maxAcceleration"];
    [coder encodeFloat:_vehicle.maximumSpeed forKey:@"maxSpeed"];
    [coder encodeFloat:_vehicle.speed forKey:@"speed"];
    [coder encodeFloat:_vehicle.position.x forKey:@"positionX"];
    [coder encodeFloat:_vehicle.position.y forKey:@"positionY"];
    [coder encodeFloat:_vehicle.position.z forKey:@"positionZ"];
}
- (id)copyWithZone:(NSZone *)zone {
    GKAgent *copy = [super copyWithZone:zone];
    copy->_vehicle = _vehicle;
    copy.behavior = [_behavior copy];
    copy.delegate = _delegate;
    return copy;
}

- (float)mass { return _vehicle.mass; }
- (void)setMass:(float)mass { _vehicle.mass = mass; }
- (float)radius { return _vehicle.radius; }
- (void)setRadius:(float)radius { _vehicle.radius = radius; }
- (float)speed { return _vehicle.speed; }
- (void)setSpeed:(float)speed { _vehicle.speed = speed; }
- (float)maxAcceleration { return _vehicle.maximumAcceleration; }
- (void)setMaxAcceleration:(float)acceleration { _vehicle.maximumAcceleration = acceleration; }
- (float)maxSpeed { return _vehicle.maximumSpeed; }
- (void)setMaxSpeed:(float)speed { _vehicle.maximumSpeed = speed; }

@end

static void Update(GKAgent *agent, NSTimeInterval seconds) {
    id<GKAgentDelegate> delegate = agent.delegate;
    if ([delegate respondsToSelector:@selector(agentWillUpdate:)]) [delegate agentWillUpdate:agent];
    GKBehavior *behavior = agent.behavior;
    vector_float3 force = behavior ? [behavior _forceOnAgent:agent seconds:seconds] : (vector_float3){0, 0, 0};
    GKVehicleMove(&agent->_vehicle, force, seconds);
    if ([delegate respondsToSelector:@selector(agentDidUpdate:)]) [delegate agentDidUpdate:agent];
}

@implementation GKAgent2D

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)init {
    if ((self = [super init])) self.rotation = M_PI_2;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) self.rotation = [coder decodeFloatForKey:@"rotation"];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeFloat:self.rotation forKey:@"rotation"];
}

- (vector_float2)position { return (vector_float2){_vehicle.position.x, _vehicle.position.z}; }
- (void)setPosition:(vector_float2)position { _vehicle.position = Ground(position); }
- (vector_float2)velocity { return (vector_float2){_vehicle.forward.x, _vehicle.forward.z} * _vehicle.speed; }
- (float)rotation { return atan2f(_vehicle.forward.z, _vehicle.forward.x); }
- (void)setRotation:(float)rotation {
    _vehicle.up = (vector_float3){0, 1, 0};
    GKVehicleTurn(&_vehicle, (vector_float3){cosf(rotation), 0, sinf(rotation)});
}
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { Update(self, seconds); }

@end

@implementation GKAgent3D

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super initWithCoder:coder])) return nil;
    if ([coder containsValueForKey:@"rightHanded"]) self.rightHanded = [coder decodeBoolForKey:@"rightHanded"];
    vector_float3 columns[3];
    for (int column = 0; column < 3; column++)
        for (int row = 0; row < 3; row++) columns[column][row] = [coder decodeFloatForKey:[NSString stringWithFormat:@"rotation%d%d", column, row]];
    self.rotation = (matrix_float3x3){{columns[0], columns[1], columns[2]}};
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeBool:self.rightHanded forKey:@"rightHanded"];
    matrix_float3x3 rotation = self.rotation;
    for (int column = 0; column < 3; column++)
        for (int row = 0; row < 3; row++) [coder encodeFloat:rotation.columns[column][row] forKey:[NSString stringWithFormat:@"rotation%d%d", column, row]];
}

- (vector_float3)position { return _vehicle.position; }
- (void)setPosition:(vector_float3)position { _vehicle.position = position; }
- (vector_float3)velocity { return _vehicle.forward * _vehicle.speed; }
- (BOOL)rightHanded { return _vehicle.handedness > 0; }
- (void)setRightHanded:(BOOL)rightHanded { _vehicle.handedness = rightHanded ? 1 : -1; }
// QUIRK: the columns are forward, up and the side. Seen after agents had moved in three directions on macOS 27.0; pinned by
// `agents` in the tests.
- (matrix_float3x3)rotation { return (matrix_float3x3){{_vehicle.forward, _vehicle.up, GKVehicleSide(&_vehicle)}}; }
- (void)setRotation:(matrix_float3x3)rotation {
    _vehicle.forward = rotation.columns[0];
    _vehicle.up = rotation.columns[1];
}
- (void)updateWithDeltaTime:(NSTimeInterval)seconds { Update(self, seconds); }

@end

#pragma mark Goals

@implementation GKGoal {
    GKSteeringKind _kind;
    NSArray *_objects;
    float _first, _second;
    BOOL _forward;
    // Where wandering has got to, to the side and up.
    vector_float2 _wandering;
}

+ (instancetype)_goalOfKind:(GKSteeringKind)kind objects:(NSArray *)objects first:(float)first second:(float)second {
    GKGoal *goal = [self new];
    goal->_kind = kind;
    goal->_objects = [objects copy];
    goal->_first = first;
    goal->_second = second;
    return goal;
}
+ (instancetype)goalToSeekAgent:(GKAgent *)agent { return [self _goalOfKind:GKSteeringSeek objects:@[agent] first:0 second:0]; }
+ (instancetype)goalToFleeAgent:(GKAgent *)agent { return [self _goalOfKind:GKSteeringFlee objects:@[agent] first:0 second:0]; }
+ (instancetype)goalToAvoidObstacles:(NSArray<GKObstacle *> *)obstacles maxPredictionTime:(NSTimeInterval)time {
    return [self _goalOfKind:GKSteeringAvoidBarriers objects:obstacles first:time second:0];
}
+ (instancetype)goalToAvoidAgents:(NSArray<GKAgent *> *)agents maxPredictionTime:(NSTimeInterval)time {
    return [self _goalOfKind:GKSteeringAvoid objects:agents first:time second:0];
}
+ (instancetype)goalToSeparateFromAgents:(NSArray<GKAgent *> *)agents maxDistance:(float)distance maxAngle:(float)angle {
    return [self _goalOfKind:GKSteeringSeparate objects:agents first:distance second:angle];
}
+ (instancetype)goalToAlignWithAgents:(NSArray<GKAgent *> *)agents maxDistance:(float)distance maxAngle:(float)angle {
    return [self _goalOfKind:GKSteeringAlign objects:agents first:distance second:angle];
}
+ (instancetype)goalToCohereWithAgents:(NSArray<GKAgent *> *)agents maxDistance:(float)distance maxAngle:(float)angle {
    return [self _goalOfKind:GKSteeringCohere objects:agents first:distance second:angle];
}
+ (instancetype)goalToReachTargetSpeed:(float)speed { return [self _goalOfKind:GKSteeringSpeed objects:@[] first:speed second:0]; }
+ (instancetype)goalToWander:(float)speed { return [self _goalOfKind:GKSteeringWander objects:@[] first:speed second:0]; }
+ (instancetype)goalToInterceptAgent:(GKAgent *)target maxPredictionTime:(NSTimeInterval)time {
    return [self _goalOfKind:GKSteeringIntercept objects:@[target] first:time second:0];
}
+ (instancetype)goalToFollowPath:(GKPath *)path maxPredictionTime:(NSTimeInterval)time forward:(BOOL)forward {
    GKGoal *goal = [self _goalOfKind:GKSteeringFollow objects:@[path] first:time second:0];
    goal->_forward = forward;
    return goal;
}
+ (instancetype)goalToStayOnPath:(GKPath *)path maxPredictionTime:(NSTimeInterval)time {
    return [self _goalOfKind:GKSteeringStay objects:@[path] first:time second:0];
}

- (id)copyWithZone:(NSZone *)zone {
    GKGoal *copy = [self.class _goalOfKind:_kind objects:_objects first:_first second:_second];
    copy->_forward = _forward;
    copy->_wandering = _wandering;
    return copy;
}

- (id)_barriers {
    id barriers = GKBarriersCreate();
    for (GKObstacle *obstacle in _objects) {
        if ([obstacle isKindOfClass:GKCircleObstacle.class]) {
            GKBarriersAddSphere(barriers, Ground(((GKCircleObstacle *)obstacle).position), ((GKCircleObstacle *)obstacle).radius);
        } else if ([obstacle isKindOfClass:GKSphereObstacle.class]) {
            GKBarriersAddSphere(barriers, ((GKSphereObstacle *)obstacle).position, ((GKSphereObstacle *)obstacle).radius);
        } else if ([obstacle isKindOfClass:GKPolygonObstacle.class]) {
            GKBarriersAddPolygon(barriers, ((GKPolygonObstacle *)obstacle)._points, ((GKPolygonObstacle *)obstacle).vertexCount);
        }
    }
    return barriers;
}

- (vector_float3)_wanderOn:(const GKVehicle *)vehicle upward:(BOOL)upward seconds:(NSTimeInterval)seconds {
    float step = _first * seconds;
    for (int axis = 0; axis < 2; axis++) _wandering[axis] = simd_clamp(_wandering[axis] + (GKRandomSource.sharedRandom.nextUniform * 2 - 1) * step, -1.0f, 1.0f);
    return GKVehicleSide(vehicle) * _wandering.x + (upward ? vehicle->up * _wandering.y : (vector_float3){0, 0, 0});
}

- (vector_float3)_forceOnAgent:(GKAgent *)agent seconds:(NSTimeInterval)seconds {
    const GKVehicle *vehicle = &agent->_vehicle;
    GKVehicle *others = NULL;
    NSInteger count = 0;
    id extra;
    switch (_kind) {
        case GKSteeringWander: return [self _wanderOn:vehicle upward:[agent isKindOfClass:GKAgent3D.class] seconds:seconds];
        case GKSteeringFollow:
        case GKSteeringStay: extra = [_objects[0] _route]; break;
        case GKSteeringAvoidBarriers: extra = [self _barriers]; break;
        default:
            others = calloc(_objects.count + 1, sizeof(GKVehicle));
            // An agent is not its own neighbor.
            for (GKAgent *other in _objects) if (other != agent || _objects.count == 1) others[count++] = other->_vehicle;
    }
    vector_float3 force = {0, 0, 0};
    BOOL isGroup = _kind >= GKSteeringAvoid && _kind <= GKSteeringCohere;
    if (!(isGroup && _objects.firstObject == agent && _objects.count == 1)) force = GKSteer(_kind, vehicle, others, count, _first, _second, _forward, extra);
    free(others);
    return force;
}

@end

#pragma mark Behaviors

/// Things with weights, by identity.
HIDDEN @interface GKWeights : NSObject <NSCopying>
@property (readonly) NSMutableArray *things;
@property (readonly) NSMutableArray<NSNumber *> *weights;
- (void)setWeight:(NSNumber *)weight of:(id)thing;
- (NSNumber *)weightOf:(id)thing;
- (void)remove:(id)thing;
- (void)removeAll;
@end

@implementation GKWeights
- (instancetype)init {
    if ((self = [super init])) {
        _things = [NSMutableArray new];
        _weights = [NSMutableArray new];
    }
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    GKWeights *copy = [GKWeights new];
    [copy.things setArray:_things];
    [copy.weights setArray:_weights];
    return copy;
}
- (void)setWeight:(NSNumber *)weight of:(id)thing {
    NSUInteger index = [_things indexOfObjectIdenticalTo:thing];
    if (index != NSNotFound) {
        _weights[index] = weight;
    } else {
        [_things addObject:thing];
        [_weights addObject:weight];
    }
}
- (NSNumber *)weightOf:(id)thing {
    NSUInteger index = [_things indexOfObjectIdenticalTo:thing];
    return index == NSNotFound ? nil : _weights[index];
}
- (void)remove:(id)thing {
    NSUInteger index = [_things indexOfObjectIdenticalTo:thing];
    if (index == NSNotFound) return;
    [_things removeObjectAtIndex:index];
    [_weights removeObjectAtIndex:index];
}
- (void)removeAll {
    [_things removeAllObjects];
    [_weights removeAllObjects];
}
@end

@implementation GKBehavior {
    GKWeights *_goals;
}

+ (instancetype)behaviorWithGoal:(GKGoal *)goal weight:(float)weight { return [self behaviorWithGoals:@[goal] andWeights:@[@(weight)]]; }
+ (instancetype)behaviorWithGoals:(NSArray<GKGoal *> *)goals {
    GKBehavior *behavior = [self new];
    for (GKGoal *goal in goals) [behavior setWeight:1 forGoal:goal];
    return behavior;
}
+ (instancetype)behaviorWithGoals:(NSArray<GKGoal *> *)goals andWeights:(NSArray<NSNumber *> *)weights {
    GKBehavior *behavior = [self new];
    for (NSUInteger index = 0; index < goals.count; index++) [behavior setWeight:weights[index].floatValue forGoal:goals[index]];
    return behavior;
}
+ (instancetype)behaviorWithWeightedGoals:(NSDictionary<GKGoal *, NSNumber *> *)goals {
    GKBehavior *behavior = [self new];
    for (GKGoal *goal in goals) [behavior setWeight:goals[goal].floatValue forGoal:goal];
    return behavior;
}
- (instancetype)init {
    if ((self = [super init])) _goals = [GKWeights new];
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    GKBehavior *copy = [[self.class allocWithZone:zone] init];
    copy->_goals = [_goals copy];
    return copy;
}

- (NSInteger)goalCount { return _goals.things.count; }
- (void)setWeight:(float)weight forGoal:(GKGoal *)goal { [_goals setWeight:@(weight) of:goal]; }
- (float)weightForGoal:(GKGoal *)goal { return [_goals weightOf:goal].floatValue; }
- (void)removeGoal:(GKGoal *)goal { [_goals remove:goal]; }
- (void)removeAllGoals { [_goals removeAll]; }
- (GKGoal *)objectAtIndexedSubscript:(NSUInteger)index { return _goals.things[index]; }
- (void)setObject:(NSNumber *)weight forKeyedSubscript:(GKGoal *)goal { [self setWeight:weight.floatValue forGoal:goal]; }
- (NSNumber *)objectForKeyedSubscript:(GKGoal *)goal { return [_goals weightOf:goal]; }
- (NSUInteger)countByEnumeratingWithState:(NSFastEnumerationState *)state objects:(id __unsafe_unretained *)buffer count:(NSUInteger)length {
    return [_goals.things countByEnumeratingWithState:state objects:buffer count:length];
}

- (vector_float3)_forceOnAgent:(GKAgent *)agent seconds:(NSTimeInterval)seconds {
    vector_float3 force = {0, 0, 0};
    for (GKGoal *goal in _goals.things) force += [goal _forceOnAgent:agent seconds:seconds] * [_goals weightOf:goal].floatValue;
    return force;
}

@end

@implementation GKCompositeBehavior {
    GKWeights *_behaviors;
}

+ (instancetype)behaviorWithBehaviors:(NSArray<GKBehavior *> *)behaviors {
    GKCompositeBehavior *composite = [self new];
    for (GKBehavior *behavior in behaviors) [composite setWeight:1 forBehavior:behavior];
    return composite;
}
+ (instancetype)behaviorWithBehaviors:(NSArray<GKBehavior *> *)behaviors andWeights:(NSArray<NSNumber *> *)weights {
    GKCompositeBehavior *composite = [self new];
    for (NSUInteger index = 0; index < behaviors.count; index++) [composite setWeight:weights[index].floatValue forBehavior:behaviors[index]];
    return composite;
}
- (instancetype)init {
    if ((self = [super init])) _behaviors = [GKWeights new];
    return self;
}
- (id)copyWithZone:(NSZone *)zone {
    GKCompositeBehavior *copy = [super copyWithZone:zone];
    copy->_behaviors = [_behaviors copy];
    return copy;
}

- (NSInteger)behaviorCount { return _behaviors.things.count; }
- (void)setWeight:(float)weight forBehavior:(GKBehavior *)behavior { [_behaviors setWeight:@(weight) of:behavior]; }
- (float)weightForBehavior:(GKBehavior *)behavior { return [_behaviors weightOf:behavior].floatValue; }
// QUIRK: by subscript, the weight of a behavior that is not here is -1. Seen on macOS 27.0; pinned by `behaviors` in the
// tests.
- (NSNumber *)objectForKeyedSubscript:(GKBehavior *)behavior { return [_behaviors weightOf:behavior] ?: @-1; }
- (void)setObject:(NSNumber *)weight forKeyedSubscript:(GKBehavior *)behavior { [self setWeight:weight.floatValue forBehavior:behavior]; }
- (void)removeBehavior:(GKBehavior *)behavior { [_behaviors remove:behavior]; }
- (void)removeAllBehaviors { [_behaviors removeAll]; }
- (GKBehavior *)objectAtIndexedSubscript:(NSUInteger)index { return _behaviors.things[index]; }

- (vector_float3)_forceOnAgent:(GKAgent *)agent seconds:(NSTimeInterval)seconds {
    vector_float3 force = [super _forceOnAgent:agent seconds:seconds];
    for (GKBehavior *behavior in _behaviors.things) force += [behavior _forceOnAgent:agent seconds:seconds] * [_behaviors weightOf:behavior].floatValue;
    return force;
}

@end

#pragma mark Paths

@implementation GKPath {
    vector_float3 *_points;
}

+ (instancetype)pathWithPoints:(vector_float2 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical {
    return [[self alloc] initWithPoints:points count:count radius:radius cyclical:cyclical];
}
+ (instancetype)pathWithFloat3Points:(vector_float3 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical {
    return [[self alloc] initWithFloat3Points:points count:count radius:radius cyclical:cyclical];
}
+ (instancetype)pathWithGraphNodes:(NSArray<GKGraphNode *> *)nodes radius:(float)radius { return [[self alloc] initWithGraphNodes:nodes radius:radius]; }

- (instancetype)initWithPoints:(vector_float2 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical {
    vector_float3 *ground = calloc(count + 1, sizeof(vector_float3));
    for (size_t index = 0; index < count; index++) ground[index] = Ground(points[index]);
    @try {
        self = [self initWithFloat3Points:ground count:count radius:radius cyclical:cyclical];
    } @finally {
        free(ground);
    }
    return self;
}
- (instancetype)initWithFloat3Points:(vector_float3 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical {
    if (count < 2) [NSException raise:NSInternalInconsistencyException format:@"A path has at least two points, not %zu", count];
    if ((self = [super init])) {
        _points = calloc(count, sizeof(vector_float3));
        memcpy(_points, points, count * sizeof(vector_float3));
        _numPoints = count;
        _radius = radius;
        _cyclical = cyclical;
    }
    return self;
}
- (instancetype)initWithGraphNodes:(NSArray<GKGraphNode *> *)nodes radius:(float)radius {
    NSMutableData *points = [NSMutableData new];
    for (GKGraphNode *node in nodes) {
        vector_float3 point;
        if ([node isKindOfClass:GKGraphNode2D.class]) {
            point = Ground(((GKGraphNode2D *)node).position);
        } else if ([node isKindOfClass:GKGraphNode3D.class]) {
            point = ((GKGraphNode3D *)node).position;
        } else {
            [NSException raise:NSInternalInconsistencyException format:@"A path is made of nodes that have points, not of a %@", node.class];
        }
        [points appendBytes:&point length:sizeof(point)];
    }
    return [self initWithFloat3Points:points.mutableBytes count:nodes.count radius:radius cyclical:NO];
}
- (void)dealloc { free(_points); }

- (vector_float2)pointAtIndex:(NSUInteger)index { return [self float2AtIndex:index]; }
- (vector_float2)float2AtIndex:(NSUInteger)index {
    vector_float3 point = [self float3AtIndex:index];
    return (vector_float2){point.x, point.z};
}
- (vector_float3)float3AtIndex:(NSUInteger)index { return index < _numPoints ? _points[index] : (vector_float3){0, 0, 0}; }
- (id)_route { return GKRouteCreate(_points, _numPoints, _radius, _cyclical); }

@end

#pragma mark Obstacles

@implementation GKObstacle
@end

@implementation GKCircleObstacle
+ (instancetype)obstacleWithRadius:(float)radius { return [[self alloc] initWithRadius:radius]; }
- (instancetype)initWithRadius:(float)radius {
    if ((self = [super init])) _radius = radius;
    return self;
}
@end

@implementation GKSphereObstacle
+ (instancetype)obstacleWithRadius:(float)radius { return [[self alloc] initWithRadius:radius]; }
- (instancetype)initWithRadius:(float)radius {
    if ((self = [super init])) _radius = radius;
    return self;
}
@end

@implementation GKPolygonObstacle {
    vector_float2 *_vertices;
}

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)obstacleWithPoints:(vector_float2 *)points count:(size_t)count { return [[self alloc] initWithPoints:points count:count]; }
- (instancetype)initWithPoints:(vector_float2 *)points count:(size_t)count {
    if ((self = [super init])) {
        _vertices = calloc(count + 1, sizeof(vector_float2));
        if (count) memcpy(_vertices, points, count * sizeof(vector_float2));
        _vertexCount = count;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    NSUInteger length = 0, count = [coder decodeIntegerForKey:@"numVertices"];
    const uint8_t *bytes = [coder decodeBytesForKey:@"vertices" returnedLength:&length];
    if (!bytes || length / sizeof(vector_float2) < count) count = 0;
    // An archive's bytes need not be where a vector may be.
    vector_float2 *points = calloc(count + 1, sizeof(vector_float2));
    if (count) memcpy(points, bytes, count * sizeof(vector_float2));
    self = [self initWithPoints:points count:count];
    free(points);
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeInteger:_vertexCount forKey:@"numVertices"];
    [coder encodeBytes:(const uint8_t *)_vertices length:_vertexCount * sizeof(vector_float2) forKey:@"vertices"];
}
- (void)dealloc { free(_vertices); }

- (vector_float2)vertexAtIndex:(NSUInteger)index { return index < _vertexCount ? _vertices[index] : (vector_float2){0, 0}; }
- (const vector_float2 *)_points { return _vertices; }

@end
