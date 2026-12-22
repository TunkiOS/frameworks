#import "Internal.h"

#pragma mark Nodes

@implementation GKGraphNode

+ (BOOL)supportsSecureCoding { return YES; }
- (instancetype)init {
    if ((self = [super init])) {
        _connected = [NSMutableArray new];
        _cornerIndex = -1;
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [self init])) return nil;
    NSArray *connected = [coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, GKGraphNode.class, nil] forKey:@"_connectedNodes"];
    if (connected) [_connected setArray:connected];
    _corner = [coder decodeObjectOfClass:GKPolygonObstacle.class forKey:@"_obstacle"];
    if ([coder containsValueForKey:@"_vertIndex"]) _cornerIndex = [coder decodeIntegerForKey:@"_vertIndex"];
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [coder encodeObject:_connected forKey:@"_connectedNodes"];
    [coder encodeInteger:_cornerIndex forKey:@"_vertIndex"];
    if (_corner) [coder encodeObject:_corner forKey:@"_obstacle"];
}
/// A node like this one that is connected to nothing.
- (instancetype)_disconnectedCopy {
    GKGraphNode *copy = [self conformsToProtocol:@protocol(NSCopying)] ? [(id<NSCopying>)self copyWithZone:nil] : [self.class new];
    [copy->_connected removeAllObjects];
    copy->_corner = _corner;
    copy->_cornerIndex = _cornerIndex;
    return copy;
}

- (NSArray<GKGraphNode *> *)connectedNodes { return [_connected copy]; }
- (void)addConnectionsToNodes:(NSArray<GKGraphNode *> *)nodes bidirectional:(BOOL)bidirectional {
    [_connected addObjectsFromArray:nodes];
    if (bidirectional) for (GKGraphNode *node in nodes) [node->_connected addObject:self];
}
- (void)removeConnectionsToNodes:(NSArray<GKGraphNode *> *)nodes bidirectional:(BOOL)bidirectional {
    for (GKGraphNode *node in nodes) {
        [_connected removeObjectIdenticalTo:node];
        if (bidirectional) [node->_connected removeObjectIdenticalTo:self];
    }
}
- (void)_removeAllConnections {
    for (GKGraphNode *node in self.connectedNodes) [node->_connected removeObjectIdenticalTo:self];
    [_connected removeAllObjects];
}

- (float)costToNode:(GKGraphNode *)node { return 1; }
- (float)estimatedCostToNode:(GKGraphNode *)node { return 0; }
- (NSArray *)findPathToNode:(GKGraphNode *)goal {
    return GKShortestPath(self, goal, ^(GKGraphNode *node) { return node.connectedNodes; },
                          ^(GKGraphNode *from, GKGraphNode *to) { return [from costToNode:to]; },
                          ^(GKGraphNode *from, GKGraphNode *to) { return [from estimatedCostToNode:to]; });
}
- (NSArray *)findPathFromNode:(GKGraphNode *)start { return [start findPathToNode:self]; }

@end

@implementation GKGraphNode2D

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)nodeWithPoint:(vector_float2)point { return [[self alloc] initWithPoint:point]; }
- (instancetype)initWithPoint:(vector_float2)point {
    if ((self = [super init])) _position = point;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _position = (vector_float2){[coder decodeFloatForKey:@"positionX"], [coder decodeFloatForKey:@"positionY"]};
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeFloat:_position.x forKey:@"positionX"];
    [coder encodeFloat:_position.y forKey:@"positionY"];
}
- (instancetype)_disconnectedCopy {
    GKGraphNode2D *copy = [super _disconnectedCopy];
    copy->_position = _position;
    return copy;
}
- (float)costToNode:(GKGraphNode *)node {
    return [node isKindOfClass:GKGraphNode2D.class] ? simd_distance(_position, ((GKGraphNode2D *)node)->_position) : [super costToNode:node];
}
- (float)estimatedCostToNode:(GKGraphNode *)node {
    return [node isKindOfClass:GKGraphNode2D.class] ? simd_distance(_position, ((GKGraphNode2D *)node)->_position) : [super estimatedCostToNode:node];
}

@end

@implementation GKGraphNode3D

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)nodeWithPoint:(vector_float3)point { return [[self alloc] initWithPoint:point]; }
- (instancetype)initWithPoint:(vector_float3)point {
    if ((self = [super init])) _position = point;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder]))
        _position = (vector_float3){[coder decodeFloatForKey:@"positionX"], [coder decodeFloatForKey:@"positionY"], [coder decodeFloatForKey:@"positionZ"]};
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeFloat:_position.x forKey:@"positionX"];
    [coder encodeFloat:_position.y forKey:@"positionY"];
    [coder encodeFloat:_position.z forKey:@"positionZ"];
}
- (instancetype)_disconnectedCopy {
    GKGraphNode3D *copy = [super _disconnectedCopy];
    copy->_position = _position;
    return copy;
}
- (float)costToNode:(GKGraphNode *)node {
    return [node isKindOfClass:GKGraphNode3D.class] ? simd_distance(_position, ((GKGraphNode3D *)node)->_position) : [super costToNode:node];
}
- (float)estimatedCostToNode:(GKGraphNode *)node {
    return [node isKindOfClass:GKGraphNode3D.class] ? simd_distance(_position, ((GKGraphNode3D *)node)->_position) : [super estimatedCostToNode:node];
}

@end

@implementation GKGridGraphNode

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)nodeWithGridPosition:(vector_int2)position { return [[self alloc] initWithGridPosition:position]; }
- (instancetype)initWithGridPosition:(vector_int2)position {
    if ((self = [super init])) _gridPosition = position;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if ((self = [super initWithCoder:coder])) _gridPosition = (vector_int2){[coder decodeIntForKey:@"positionX"], [coder decodeIntForKey:@"positionY"]};
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeInt:_gridPosition.x forKey:@"positionX"];
    [coder encodeInt:_gridPosition.y forKey:@"positionY"];
}
- (instancetype)_disconnectedCopy {
    GKGridGraphNode *copy = [super _disconnectedCopy];
    copy->_gridPosition = _gridPosition;
    return copy;
}
- (float)_distanceToNode:(GKGridGraphNode *)node { return simd_distance(simd_float(_gridPosition), simd_float(node->_gridPosition)); }
- (float)costToNode:(GKGraphNode *)node {
    return [node isKindOfClass:GKGridGraphNode.class] ? [self _distanceToNode:(id)node] : [super costToNode:node];
}
- (float)estimatedCostToNode:(GKGraphNode *)node {
    return [node isKindOfClass:GKGridGraphNode.class] ? [self _distanceToNode:(id)node] : [super estimatedCostToNode:node];
}

@end

#pragma mark Graphs

@implementation GKGraph

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)graphWithNodes:(NSArray<GKGraphNode *> *)nodes { return [[self alloc] initWithNodes:nodes]; }
- (instancetype)init { return [self initWithNodes:@[]]; }
- (instancetype)initWithNodes:(NSArray<GKGraphNode *> *)nodes {
    if ((self = [super init])) _all = [nodes mutableCopy] ?: [NSMutableArray new];
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    return [self initWithNodes:[coder decodeObjectOfClasses:[NSSet setWithObjects:NSArray.class, GKGraphNode.class, nil] forKey:@"_nodes"] ?: @[]];
}
- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:_all forKey:@"_nodes"]; }

/// A graph with nodes of its own that are connected as these are. Connections that lead out of the graph are left out.
- (instancetype)_copyWithNodes:(NSMapTable<GKGraphNode *, GKGraphNode *> *)copies {
    GKGraph *copy = [[self.class alloc] initWithNodes:@[]];
    for (GKGraphNode *node in _all) {
        if (![copies objectForKey:node]) [copies setObject:[node _disconnectedCopy] forKey:node];
        [copy->_all addObject:[copies objectForKey:node]];
    }
    for (GKGraphNode *node in copies) {
        GKGraphNode *twin = [copies objectForKey:node];
        for (GKGraphNode *other in node->_connected) {
            GKGraphNode *otherTwin = [copies objectForKey:other];
            if (otherTwin) [twin->_connected addObject:otherTwin];
        }
    }
    return copy;
}
- (id)copyWithZone:(NSZone *)zone {
    return [self _copyWithNodes:[NSMapTable mapTableWithKeyOptions:NSPointerFunctionsObjectPointerPersonality valueOptions:NSPointerFunctionsStrongMemory]];
}

- (NSArray<GKGraphNode *> *)nodes { return [_all copy]; }
- (void)addNodes:(NSArray<GKGraphNode *> *)nodes { [_all addObjectsFromArray:nodes]; }
- (void)removeNodes:(NSArray<GKGraphNode *> *)nodes {
    NSHashTable *removed = [NSHashTable hashTableWithOptions:NSPointerFunctionsObjectPointerPersonality];
    for (GKGraphNode *node in nodes) {
        [node _removeAllConnections];
        [_all removeObjectIdenticalTo:node];
        [removed addObject:node];
    }
    // Some can lead here from one side only.
    for (GKGraphNode *node in _all) {
        [node->_connected filterUsingPredicate:[NSPredicate predicateWithBlock:^(id other, NSDictionary *bindings) { return (BOOL)![removed containsObject:other]; }]];
    }
}
- (void)connectNodeToLowestCostNode:(GKGraphNode *)node bidirectional:(BOOL)bidirectional {
    GKGraphNode *nearest;
    float lowest = INFINITY;
    for (GKGraphNode *other in _all) {
        if (other == node) continue;
        float cost = [node costToNode:other];
        if (cost < lowest) {
            lowest = cost;
            nearest = other;
        }
    }
    if ([_all indexOfObjectIdenticalTo:node] == NSNotFound) [self addNodes:@[node]];
    if (nearest) [node addConnectionsToNodes:@[nearest] bidirectional:bidirectional];
}
- (NSArray *)findPathFromNode:(GKGraphNode *)start toNode:(GKGraphNode *)end { return [start findPathToNode:end]; }

@end

@implementation GKGridGraph {
    Class _nodeClass;
}

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)graphFromGridStartingAt:(vector_int2)origin width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonals {
    return [[self alloc] initFromGridStartingAt:origin width:width height:height diagonalsAllowed:diagonals];
}
+ (instancetype)graphFromGridStartingAt:(vector_int2)origin width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonals nodeClass:(Class)nodeClass {
    return [[self alloc] initFromGridStartingAt:origin width:width height:height diagonalsAllowed:diagonals nodeClass:nodeClass];
}
- (instancetype)initFromGridStartingAt:(vector_int2)origin width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonals {
    return [self initFromGridStartingAt:origin width:width height:height diagonalsAllowed:diagonals nodeClass:GKGridGraphNode.class];
}
- (instancetype)initFromGridStartingAt:(vector_int2)origin width:(int)width height:(int)height diagonalsAllowed:(BOOL)diagonals nodeClass:(Class)nodeClass {
    if (!(self = [super initWithNodes:@[]])) return nil;
    _gridOrigin = origin;
    _gridWidth = MAX(0, width);
    _gridHeight = MAX(0, height);
    _diagonalsAllowed = diagonals;
    _nodeClass = nodeClass;
    for (int x = 0; x < width; x++)
        for (int y = 0; y < height; y++) [_all addObject:[[nodeClass alloc] initWithGridPosition:origin + (vector_int2){x, y}]];
    // Column by column, a neighbor's place is known.
    for (int x = 0; x < width; x++)
        for (int y = 0; y < height; y++)
            for (int step = 0; step < 9; step++) {
                int column = x + step / 3 - 1, row = y + step % 3 - 1;
                if (step == 4 || column < 0 || row < 0 || column >= width || row >= height || (!diagonals && step % 2 == 0)) continue;
                [_all[x * height + y]->_connected addObject:_all[column * height + row]];
            }
    return self;
}
- (instancetype)initWithNodes:(NSArray<GKGraphNode *> *)nodes {
    if ((self = [super initWithNodes:nodes])) _nodeClass = GKGridGraphNode.class;
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super initWithCoder:coder])) return nil;
    _gridOrigin = (vector_int2){[coder decodeIntForKey:@"gridOriginX"], [coder decodeIntForKey:@"gridOriginY"]};
    _gridWidth = [coder decodeIntegerForKey:@"gridWidth"];
    _gridHeight = [coder decodeIntegerForKey:@"gridHeight"];
    _diagonalsAllowed = [coder decodeBoolForKey:@"diagonalsAllowed"];
    if (_all.count) _nodeClass = _all[0].class;
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeInt:_gridOrigin.x forKey:@"gridOriginX"];
    [coder encodeInt:_gridOrigin.y forKey:@"gridOriginY"];
    [coder encodeInteger:_gridWidth forKey:@"gridWidth"];
    [coder encodeInteger:_gridHeight forKey:@"gridHeight"];
    [coder encodeBool:_diagonalsAllowed forKey:@"diagonalsAllowed"];
}
- (instancetype)_copyWithNodes:(NSMapTable *)copies {
    GKGridGraph *copy = [super _copyWithNodes:copies];
    copy->_gridOrigin = _gridOrigin;
    copy->_gridWidth = _gridWidth;
    copy->_gridHeight = _gridHeight;
    copy->_diagonalsAllowed = _diagonalsAllowed;
    copy->_nodeClass = _nodeClass;
    return copy;
}

- (id)nodeAtGridPosition:(vector_int2)position {
    // It is there unless a node was removed.
    vector_int2 offset = position - _gridOrigin;
    if (offset.x < 0 || offset.y < 0 || offset.x >= (NSInteger)_gridWidth || offset.y >= (NSInteger)_gridHeight) return nil;
    NSUInteger index = offset.x * _gridHeight + offset.y;
    if (index < _all.count && simd_equal(((GKGridGraphNode *)_all[index]).gridPosition, position)) return _all[index];
    for (GKGridGraphNode *node in _all) if (simd_equal(node.gridPosition, position)) return node;
    return nil;
}
- (void)connectNodeToAdjacentNodes:(GKGridGraphNode *)node {
    if ([_all indexOfObjectIdenticalTo:node] == NSNotFound) [self addNodes:@[node]];
    for (int step = 0; step < 9; step++) {
        if (step == 4 || (!_diagonalsAllowed && step % 2 == 0)) continue;
        GKGridGraphNode *other = [self nodeAtGridPosition:node.gridPosition + (vector_int2){step / 3 - 1, step % 3 - 1}];
        if (other && other != node) [node addConnectionsToNodes:@[other] bidirectional:YES];
    }
}
- (Class)classForGenericArgumentAtIndex:(NSUInteger)index { return _nodeClass; }

@end

#pragma mark Graphs around obstacles

// QUIRK: the corners are a little farther out than the radius. Seen in the positions of nodes for four polygons on
// macOS 27.0; pinned by `obstacleGraphs` in the tests. It keeps a way along an edge from touching it.
static const float Margin = 1e-4;

/// A polygon with an outline around it.
HIDDEN @interface GKOutlined : NSObject {
@package
    GKPolygonObstacle *_obstacle;
    NSInteger _count;
    vector_float2 *_outline, *_corners;
    vector_float2 _minimum, _maximum;
}
- (instancetype)initWithObstacle:(GKPolygonObstacle *)obstacle radius:(float)radius;
@end

@implementation GKOutlined
- (instancetype)initWithObstacle:(GKPolygonObstacle *)obstacle radius:(float)radius {
    if ((self = [super init])) {
        _obstacle = obstacle;
        _count = obstacle.vertexCount;
        _outline = calloc(_count + 1, sizeof(vector_float2));
        _corners = calloc(_count + 1, sizeof(vector_float2));
        GKOutline(obstacle._points, _count, radius, _outline);
        GKOutline(obstacle._points, _count, radius + Margin, _corners);
        _minimum = (vector_float2){INFINITY, INFINITY};
        _maximum = -_minimum;
        for (NSInteger index = 0; index < _count; index++) {
            _minimum = simd_min(_minimum, simd_min(_outline[index], obstacle._points[index]));
            _maximum = simd_max(_maximum, simd_max(_outline[index], obstacle._points[index]));
        }
    }
    return self;
}
- (void)dealloc {
    free(_outline);
    free(_corners);
}
- (BOOL)blocksFrom:(vector_float2)start to:(vector_float2)end withoutRadius:(BOOL)withoutRadius {
    vector_float2 low = simd_min(start, end), high = simd_max(start, end);
    if (low.x > _maximum.x || low.y > _maximum.y || high.x < _minimum.x || high.y < _minimum.y) return NO;
    return GKBlocks(withoutRadius ? _obstacle._points : _outline, _count, start, end);
}
@end

@implementation GKObstacleGraph {
    Class _nodeClass;
    NSMutableArray<GKOutlined *> *_outlined;
    // The nodes that came from outside, with what each does not mind.
    NSMutableArray<GKGraphNode2D *> *_joined;
    NSMapTable<GKGraphNode *, NSArray *> *_ignored, *_ignoredRadius;
    NSMapTable<GKGraphNode *, NSHashTable *> *_locked;
}

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)graphWithObstacles:(NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)radius {
    return [[self alloc] initWithObstacles:obstacles bufferRadius:radius];
}
+ (instancetype)graphWithObstacles:(NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)radius nodeClass:(Class)nodeClass {
    return [[self alloc] initWithObstacles:obstacles bufferRadius:radius nodeClass:nodeClass];
}
- (instancetype)initWithObstacles:(NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)radius {
    return [self initWithObstacles:obstacles bufferRadius:radius nodeClass:GKGraphNode2D.class];
}
- (instancetype)initWithObstacles:(NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)radius nodeClass:(Class)nodeClass {
    if (!(self = [self initWithNodes:@[]])) return nil;
    _bufferRadius = radius;
    _nodeClass = nodeClass;
    [self addObstacles:obstacles];
    return self;
}
- (instancetype)initWithNodes:(NSArray<GKGraphNode *> *)nodes {
    if ((self = [super initWithNodes:nodes])) {
        NSPointerFunctionsOptions identity = NSPointerFunctionsObjectPointerPersonality;
        _nodeClass = GKGraphNode2D.class;
        _outlined = [NSMutableArray new];
        _joined = [NSMutableArray new];
        _ignored = [NSMapTable mapTableWithKeyOptions:identity valueOptions:NSPointerFunctionsStrongMemory];
        _ignoredRadius = [NSMapTable mapTableWithKeyOptions:identity valueOptions:NSPointerFunctionsStrongMemory];
        _locked = [NSMapTable mapTableWithKeyOptions:identity valueOptions:NSPointerFunctionsStrongMemory];
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super initWithCoder:coder])) return nil;
    _bufferRadius = [coder decodeFloatForKey:@"bufferRadius"];
    NSSet *classes = [NSSet setWithObjects:NSArray.class, GKPolygonObstacle.class, GKGraphNode.class, nil];
    for (GKPolygonObstacle *obstacle in [coder decodeObjectOfClasses:classes forKey:@"_sourceObstacles"])
        [_outlined addObject:[[GKOutlined alloc] initWithObstacle:obstacle radius:_bufferRadius]];
    [_joined setArray:[coder decodeObjectOfClasses:classes forKey:@"_joinedNodes"] ?: @[]];
    for (GKGraphNode *node in _all) if (node->_corner) _nodeClass = node.class;
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeFloat:_bufferRadius forKey:@"bufferRadius"];
    [coder encodeObject:self.obstacles forKey:@"_sourceObstacles"];
    [coder encodeObject:_joined forKey:@"_joinedNodes"];
}
- (instancetype)_copyWithNodes:(NSMapTable *)copies {
    GKObstacleGraph *copy = [super _copyWithNodes:copies];
    copy->_bufferRadius = _bufferRadius;
    copy->_nodeClass = _nodeClass;
    [copy->_outlined setArray:_outlined];
    for (GKGraphNode2D *node in _joined) [copy->_joined addObject:[copies objectForKey:node]];
    for (GKGraphNode *node in _ignored) [copy->_ignored setObject:[_ignored objectForKey:node] forKey:[copies objectForKey:node]];
    for (GKGraphNode *node in _ignoredRadius) [copy->_ignoredRadius setObject:[_ignoredRadius objectForKey:node] forKey:[copies objectForKey:node]];
    for (GKGraphNode *node in _locked)
        for (GKGraphNode *other in [_locked objectForKey:node])
            if ([copies objectForKey:node] && [copies objectForKey:other]) [copy lockConnectionFromNode:[copies objectForKey:node] toNode:[copies objectForKey:other]];
    return copy;
}

- (NSArray<GKPolygonObstacle *> *)obstacles {
    NSMutableArray *obstacles = [NSMutableArray new];
    for (GKOutlined *outlined in _outlined) [obstacles addObject:outlined->_obstacle];
    return obstacles;
}

- (BOOL)_canSeeFrom:(GKGraphNode2D *)start to:(GKGraphNode2D *)end past:(NSArray<GKOutlined *> *)obstacles {
    for (GKOutlined *outlined in obstacles) {
        GKPolygonObstacle *obstacle = outlined->_obstacle;
        if ([[_ignored objectForKey:start] containsObject:obstacle] || [[_ignored objectForKey:end] containsObject:obstacle]) continue;
        BOOL withoutRadius = [[_ignoredRadius objectForKey:start] containsObject:obstacle] || [[_ignoredRadius objectForKey:end] containsObject:obstacle];
        if ([outlined blocksFrom:start.position to:end.position withoutRadius:withoutRadius]) return NO;
    }
    return YES;
}
/// The corners of obstacles and the nodes that were connected around them.
- (NSArray<GKGraphNode2D *> *)_placedNodes {
    NSMutableArray *placed = [NSMutableArray new];
    for (GKGraphNode *node in _all) if (node->_corner) [placed addObject:node];
    [placed addObjectsFromArray:_joined];
    return placed;
}
static void Connect(GKObstacleGraph *graph, GKGraphNode2D *from, GKGraphNode2D *to, BOOL isOpen) {
    if ([graph isConnectionLockedFromNode:from toNode:to]) return;
    BOOL isConnected = [from->_connected indexOfObjectIdenticalTo:to] != NSNotFound;
    if (isOpen && !isConnected) [from->_connected addObject:to];
    if (!isOpen && isConnected) [from->_connected removeObjectIdenticalTo:to];
}
/// Connects each of some nodes with all that it sees.
- (void)_connectNodes:(NSArray<GKGraphNode2D *> *)nodes {
    NSMutableArray<GKGraphNode2D *> *others = [self._placedNodes mutableCopy];
    [others removeObjectsInArray:nodes];
    for (GKGraphNode2D *node in nodes) {
        for (GKGraphNode2D *other in others) {
            BOOL isOpen = [self _canSeeFrom:node to:other past:_outlined];
            Connect(self, node, other, isOpen);
            Connect(self, other, node, isOpen);
        }
        [others addObject:node];
    }
}

- (void)addObstacles:(NSArray<GKPolygonObstacle *> *)obstacles {
    NSArray<GKGraphNode2D *> *old = self._placedNodes;
    NSMutableArray *added = [NSMutableArray new], *corners = [NSMutableArray new];
    for (GKPolygonObstacle *obstacle in obstacles) {
        GKOutlined *outlined = [[GKOutlined alloc] initWithObstacle:obstacle radius:_bufferRadius];
        [added addObject:outlined];
        for (NSInteger index = 0; index < outlined->_count; index++) {
            GKGraphNode2D *corner = [(GKGraphNode2D *)[_nodeClass alloc] initWithPoint:outlined->_corners[index]];
            corner->_corner = obstacle;
            corner->_cornerIndex = index;
            [corners addObject:corner];
        }
    }
    [_outlined addObjectsFromArray:added];
    for (GKGraphNode2D *node in old)
        for (GKGraphNode2D *other in node.connectedNodes)
            if ([other isKindOfClass:GKGraphNode2D.class] && ![self _canSeeFrom:node to:other past:added]) Connect(self, node, other, NO);
    [self addNodes:corners];
    [self _connectNodes:corners];
}
- (void)removeObstacles:(NSArray<GKPolygonObstacle *> *)obstacles {
    NSMutableArray *corners = [NSMutableArray new];
    for (GKGraphNode *node in _all) if (node->_corner && [obstacles indexOfObjectIdenticalTo:node->_corner] != NSNotFound) [corners addObject:node];
    for (GKOutlined *outlined in [_outlined copy]) if ([obstacles indexOfObjectIdenticalTo:outlined->_obstacle] != NSNotFound) [_outlined removeObject:outlined];
    [self removeNodes:corners];
    [self _connectNodes:self._placedNodes];
}
- (void)removeAllObstacles {
    // Nothing is left for a lock to hold on to.
    [_locked removeAllObjects];
    [self removeObstacles:self.obstacles];
}
- (NSArray *)nodesForObstacle:(GKPolygonObstacle *)obstacle {
    NSMutableArray *nodes = [NSMutableArray new];
    for (GKGraphNode *node in _all) if (node->_corner == obstacle && obstacle) [nodes addObject:node];
    return nodes;
}
- (void)removeNodes:(NSArray<GKGraphNode *> *)nodes {
    [super removeNodes:nodes];
    for (GKGraphNode *node in nodes) {
        [_joined removeObjectIdenticalTo:(id)node];
        [_ignored removeObjectForKey:node];
        [_ignoredRadius removeObjectForKey:node];
        [_locked removeObjectForKey:node];
    }
}

- (void)_connectNode:(GKGraphNode2D *)node ignoring:(NSArray *)ignored ignoringRadius:(NSArray *)ignoredRadius {
    if ([_all indexOfObjectIdenticalTo:node] == NSNotFound) [self addNodes:@[node]];
    if (!node->_corner && [_joined indexOfObjectIdenticalTo:node] == NSNotFound) [_joined addObject:node];
    [_ignored setObject:[ignored copy] forKey:node];
    [_ignoredRadius setObject:[ignoredRadius copy] forKey:node];
    [self _connectNodes:@[node]];
}
- (void)connectNodeUsingObstacles:(GKGraphNode2D *)node { [self _connectNode:node ignoring:@[] ignoringRadius:@[]]; }
- (void)connectNodeUsingObstacles:(GKGraphNode2D *)node ignoringObstacles:(NSArray<GKPolygonObstacle *> *)obstacles {
    [self _connectNode:node ignoring:obstacles ignoringRadius:@[]];
}
- (void)connectNodeUsingObstacles:(GKGraphNode2D *)node ignoringBufferRadiusOfObstacles:(NSArray<GKPolygonObstacle *> *)obstacles {
    [self _connectNode:node ignoring:@[] ignoringRadius:obstacles];
}

- (void)lockConnectionFromNode:(GKGraphNode2D *)start toNode:(GKGraphNode2D *)end {
    if (![_locked objectForKey:start]) [_locked setObject:[NSHashTable hashTableWithOptions:NSPointerFunctionsObjectPointerPersonality] forKey:start];
    [[_locked objectForKey:start] addObject:end];
}
- (void)unlockConnectionFromNode:(GKGraphNode2D *)start toNode:(GKGraphNode2D *)end { [[_locked objectForKey:start] removeObject:end]; }
- (BOOL)isConnectionLockedFromNode:(GKGraphNode2D *)start toNode:(GKGraphNode2D *)end { return [[_locked objectForKey:start] containsObject:end]; }
- (Class)classForGenericArgumentAtIndex:(NSUInteger)index { return _nodeClass; }

@end

#pragma mark Graphs of triangles

@implementation GKMeshGraph {
    Class _nodeClass;
    vector_float2 _minimum, _maximum;
    NSMutableArray<GKPolygonObstacle *> *_obstacles;
    NSMutableData *_triangles;
    // The nodes of each triangle, and all of them.
    NSMutableArray<NSArray<GKGraphNode2D *> *> *_nodesOfTriangles;
    NSMutableArray<GKGraphNode2D *> *_meshNodes;
}

+ (BOOL)supportsSecureCoding { return YES; }
+ (instancetype)graphWithBufferRadius:(float)radius minCoordinate:(vector_float2)minimum maxCoordinate:(vector_float2)maximum {
    return [[self alloc] initWithBufferRadius:radius minCoordinate:minimum maxCoordinate:maximum];
}
+ (instancetype)graphWithBufferRadius:(float)radius minCoordinate:(vector_float2)minimum maxCoordinate:(vector_float2)maximum nodeClass:(Class)nodeClass {
    return [[self alloc] initWithBufferRadius:radius minCoordinate:minimum maxCoordinate:maximum nodeClass:nodeClass];
}
- (instancetype)initWithBufferRadius:(float)radius minCoordinate:(vector_float2)minimum maxCoordinate:(vector_float2)maximum {
    return [self initWithBufferRadius:radius minCoordinate:minimum maxCoordinate:maximum nodeClass:GKGraphNode2D.class];
}
- (instancetype)initWithBufferRadius:(float)radius minCoordinate:(vector_float2)minimum maxCoordinate:(vector_float2)maximum nodeClass:(Class)nodeClass {
    if (!(self = [self initWithNodes:@[]])) return nil;
    _bufferRadius = radius;
    _minimum = minimum;
    _maximum = maximum;
    _nodeClass = nodeClass;
    return self;
}
- (instancetype)initWithNodes:(NSArray<GKGraphNode *> *)nodes {
    if ((self = [super initWithNodes:nodes])) {
        _nodeClass = GKGraphNode2D.class;
        _triangulationMode = GKMeshGraphTriangulationModeVertices;
        _obstacles = [NSMutableArray new];
        _triangles = [NSMutableData new];
        _nodesOfTriangles = [NSMutableArray new];
        _meshNodes = [NSMutableArray new];
    }
    return self;
}
- (instancetype)initWithCoder:(NSCoder *)coder {
    if (!(self = [super initWithCoder:coder])) return nil;
    _bufferRadius = [coder decodeFloatForKey:@"bufferRadius"];
    _minimum = (vector_float2){[coder decodeFloatForKey:@"minX"], [coder decodeFloatForKey:@"minY"]};
    _maximum = (vector_float2){[coder decodeFloatForKey:@"maxX"], [coder decodeFloatForKey:@"maxY"]};
    Class nodeClass = NSClassFromString([coder decodeObjectOfClass:NSString.class forKey:@"class"] ?: @"");
    if ([nodeClass isSubclassOfClass:GKGraphNode2D.class]) _nodeClass = nodeClass;
    if ([coder containsValueForKey:@"triangulationMode"]) _triangulationMode = [coder decodeIntegerForKey:@"triangulationMode"];
    NSSet *classes = [NSSet setWithObjects:NSArray.class, NSData.class, GKPolygonObstacle.class, GKGraphNode.class, nil];
    [_obstacles setArray:[coder decodeObjectOfClasses:classes forKey:@"_sourceObstacles"] ?: @[]];
    NSData *triangles = [coder decodeObjectOfClass:NSData.class forKey:@"triangles"];
    NSArray *nodes = [coder decodeObjectOfClasses:classes forKey:@"triangleNodes"];
    if (triangles.length == nodes.count * sizeof(GKTriangle)) {
        [_triangles setData:triangles];
        [_nodesOfTriangles setArray:nodes];
        [self _gatherMeshNodes];
    }
    return self;
}
- (void)encodeWithCoder:(NSCoder *)coder {
    [super encodeWithCoder:coder];
    [coder encodeFloat:_bufferRadius forKey:@"bufferRadius"];
    [coder encodeFloat:_minimum.x forKey:@"minX"];
    [coder encodeFloat:_minimum.y forKey:@"minY"];
    [coder encodeFloat:_maximum.x forKey:@"maxX"];
    [coder encodeFloat:_maximum.y forKey:@"maxY"];
    [coder encodeObject:NSStringFromClass(_nodeClass) forKey:@"class"];
    [coder encodeInteger:_triangulationMode forKey:@"triangulationMode"];
    [coder encodeObject:_obstacles forKey:@"_sourceObstacles"];
    [coder encodeObject:[_triangles copy] forKey:@"triangles"];
    [coder encodeObject:_nodesOfTriangles forKey:@"triangleNodes"];
}
- (instancetype)_copyWithNodes:(NSMapTable *)copies {
    GKMeshGraph *copy = [super _copyWithNodes:copies];
    copy->_bufferRadius = _bufferRadius;
    copy->_minimum = _minimum;
    copy->_maximum = _maximum;
    copy->_nodeClass = _nodeClass;
    copy->_triangulationMode = _triangulationMode;
    [copy->_obstacles setArray:_obstacles];
    [copy->_triangles setData:_triangles];
    for (NSArray<GKGraphNode2D *> *nodes in _nodesOfTriangles) {
        NSMutableArray *twins = [NSMutableArray new];
        for (GKGraphNode2D *node in nodes) if ([copies objectForKey:node]) [twins addObject:[copies objectForKey:node]];
        [copy->_nodesOfTriangles addObject:twins];
    }
    [copy _gatherMeshNodes];
    return copy;
}
- (void)_gatherMeshNodes {
    [_meshNodes removeAllObjects];
    for (NSArray<GKGraphNode2D *> *nodes in _nodesOfTriangles)
        for (GKGraphNode2D *node in nodes) if ([_meshNodes indexOfObjectIdenticalTo:node] == NSNotFound) [_meshNodes addObject:node];
}

- (NSArray<GKPolygonObstacle *> *)obstacles { return [_obstacles copy]; }
- (void)addObstacles:(NSArray<GKPolygonObstacle *> *)obstacles { [_obstacles addObjectsFromArray:obstacles]; }
- (void)removeObstacles:(NSArray<GKPolygonObstacle *> *)obstacles { for (id obstacle in obstacles) [_obstacles removeObjectIdenticalTo:obstacle]; }
- (NSUInteger)triangleCount { return _triangles.length / sizeof(GKTriangle); }
- (GKTriangle)triangleAtIndex:(NSUInteger)index {
    return index < self.triangleCount ? ((const GKTriangle *)_triangles.bytes)[index] : (GKTriangle){};
}

static NSArray *PointKey(vector_float2 point) { return @[@(point.x), @(point.y)]; }

// QUIRK: with nodes in the middle of edges, corners are connected along the edges with those only, and centers only within
// their triangle; without them, corners and the centers of neighbors are connected with each other. Seen with all seven modes
// on macOS 27.0; pinned by `meshGraphs` in the tests.
- (void)triangulate {
    [self removeNodes:_meshNodes];
    [_meshNodes removeAllObjects];
    [_nodesOfTriangles removeAllObjects];
    _triangles.length = 0;

    NSMutableData *points = [NSMutableData new], *counts = [NSMutableData new];
    for (GKPolygonObstacle *obstacle in _obstacles) {
        GKOutlined *outlined = [[GKOutlined alloc] initWithObstacle:obstacle radius:_bufferRadius];
        [points appendBytes:outlined->_outline length:outlined->_count * sizeof(vector_float2)];
        [counts appendBytes:&outlined->_count length:sizeof(NSInteger)];
    }
    vector_float2 none = {0, 0};
    NSInteger zero = 0;
    NSMutableData *triangles = _triangles;
    GKTriangulate(_minimum, _maximum, points.length ? points.bytes : &none, counts.length ? counts.bytes : &zero, _obstacles.count,
                  ^(vector_float2 a, vector_float2 b, vector_float2 c) {
        GKTriangle triangle = {{(vector_float3){a.x, a.y, 0}, (vector_float3){b.x, b.y, 0}, (vector_float3){c.x, c.y, 0}}};
        [triangles appendBytes:&triangle length:sizeof(triangle)];
    });

    // Triangles share the nodes of their corners and edges.
    NSMutableDictionary<NSArray *, GKGraphNode2D *> *corners = [NSMutableDictionary new], *middles = [NSMutableDictionary new], *centers = [NSMutableDictionary new];
    GKGraphNode2D *(^node)(NSMutableDictionary *, vector_float2) = ^(NSMutableDictionary *shared, vector_float2 point) {
        GKGraphNode2D *node = shared[PointKey(point)];
        if (!node) {
            node = shared[PointKey(point)] = [(GKGraphNode2D *)[self->_nodeClass alloc] initWithPoint:point];
            [self->_meshNodes addObject:node];
        }
        return node;
    };
    void (^connect)(GKGraphNode2D *, GKGraphNode2D *) = ^(GKGraphNode2D *a, GKGraphNode2D *b) {
        if ([a->_connected indexOfObjectIdenticalTo:b] == NSNotFound) [a addConnectionsToNodes:@[b] bidirectional:YES];
    };
    BOOL hasCorners = _triangulationMode & GKMeshGraphTriangulationModeVertices, hasCenters = _triangulationMode & GKMeshGraphTriangulationModeCenters;
    BOOL hasMiddles = _triangulationMode & GKMeshGraphTriangulationModeEdgeMidpoints;
    for (NSUInteger index = 0; index < self.triangleCount; index++) {
        GKTriangle triangle = [self triangleAtIndex:index];
        NSMutableArray<GKGraphNode2D *> *all = [NSMutableArray new], *outer = [NSMutableArray new], *halves = [NSMutableArray new];
        vector_float2 middle = {0, 0};
        for (int corner = 0; corner < 3; corner++) {
            vector_float2 point = triangle.points[corner].xy, next = triangle.points[(corner + 1) % 3].xy;
            middle += point / 3;
            if (hasCorners) [outer addObject:node(corners, point)];
            if (hasMiddles) [halves addObject:node(middles, (point + next) / 2)];
        }
        for (int corner = 0; corner < 3; corner++) {
            if (hasMiddles) connect(halves[corner], halves[(corner + 1) % 3]);
            if (hasCorners && !hasMiddles) connect(outer[corner], outer[(corner + 1) % 3]);
            if (hasCorners && hasMiddles) {
                connect(outer[corner], halves[corner]);
                connect(outer[corner], halves[(corner + 2) % 3]);
            }
        }
        [all addObjectsFromArray:outer];
        [all addObjectsFromArray:halves];
        if (hasCenters) {
            GKGraphNode2D *center = node(centers, middle);
            for (GKGraphNode2D *other in all) connect(center, other);
            [all addObject:center];
            for (NSUInteger before = 0; before < index && !hasMiddles; before++) {
                GKTriangle other = [self triangleAtIndex:before];
                int shared = 0;
                for (int pair = 0; pair < 9; pair++) shared += simd_equal(triangle.points[pair / 3], other.points[pair % 3]);
                if (shared == 2) connect(center, _nodesOfTriangles[before].lastObject);
            }
        }
        [_nodesOfTriangles addObject:all];
    }
    [self addNodes:_meshNodes];
}

- (void)connectNodeUsingObstacles:(GKGraphNode2D *)node {
    if ([_all indexOfObjectIdenticalTo:node] == NSNotFound) [self addNodes:@[node]];
    for (NSUInteger index = 0; index < self.triangleCount; index++) {
        GKTriangle triangle = [self triangleAtIndex:index];
        vector_float2 points[3] = {triangle.points[0].xy, triangle.points[1].xy, triangle.points[2].xy};
        if (!GKContains(points, 3, node.position)) continue;
        for (GKGraphNode2D *other in _nodesOfTriangles[index])
            if (other != node && [node->_connected indexOfObjectIdenticalTo:other] == NSNotFound) [node addConnectionsToNodes:@[other] bidirectional:YES];
        return;
    }
}
- (Class)classForGenericArgumentAtIndex:(NSUInteger)index { return _nodeClass; }

@end
