#import "Internal.h"

static vector_float3 Flat(vector_float2 point) { return simd_make_float3(point, 0); }

@interface GKQuadtreeNode () {
@package
    id _cell;
}
@end

@implementation GKQuadtreeNode
- (GKQuad)quad {
    vector_float3 minimum = {0, 0, 0}, maximum = {0, 0, 0};
    if (_cell) GKCellGetRegion(_cell, &minimum, &maximum);
    return (GKQuad){minimum.xy, maximum.xy};
}
@end

@implementation GKQuadtree {
    id _tree;
}

+ (instancetype)quadtreeWithBoundingQuad:(GKQuad)quad minimumCellSize:(float)size { return [[self alloc] initWithBoundingQuad:quad minimumCellSize:size]; }
- (instancetype)initWithBoundingQuad:(GKQuad)quad minimumCellSize:(float)size {
    if ((self = [super init])) _tree = GKCellTreeCreate(Flat(quad.quadMin), Flat(quad.quadMax), size);
    return self;
}
- (GKQuadtreeNode *)addElement:(NSObject *)element withPoint:(vector_float2)point { return [self addElement:element withQuad:(GKQuad){point, point}]; }
- (GKQuadtreeNode *)addElement:(NSObject *)element withQuad:(GKQuad)quad {
    GKQuadtreeNode *node = [GKQuadtreeNode new];
    node->_cell = GKCellTreeAdd(_tree, element, Flat(quad.quadMin), Flat(quad.quadMax));
    return node;
}
- (NSArray *)elementsAtPoint:(vector_float2)point { return GKCellTreeElementsAtPoint(_tree, Flat(point)); }
- (NSArray *)elementsInQuad:(GKQuad)quad { return GKCellTreeElements(_tree, Flat(quad.quadMin), Flat(quad.quadMax), YES); }
- (BOOL)removeElement:(NSObject *)element { return GKCellTreeRemove(_tree, element, nil); }
- (BOOL)removeElement:(NSObject *)element withNode:(GKQuadtreeNode *)node { return node->_cell && GKCellTreeRemove(_tree, element, node->_cell); }

@end

@interface GKOctreeNode () {
@package
    id _cell;
}
@end

@implementation GKOctreeNode
- (GKBox)box {
    GKBox box = {{0, 0, 0}, {0, 0, 0}};
    if (_cell) GKCellGetRegion(_cell, &box.boxMin, &box.boxMax);
    return box;
}
@end

@implementation GKOctree {
    id _tree;
}

+ (instancetype)octreeWithBoundingBox:(GKBox)box minimumCellSize:(float)size { return [[self alloc] initWithBoundingBox:box minimumCellSize:size]; }
- (instancetype)initWithBoundingBox:(GKBox)box minimumCellSize:(float)size {
    if ((self = [super init])) _tree = GKCellTreeCreate(box.boxMin, box.boxMax, size);
    return self;
}
- (GKOctreeNode *)addElement:(NSObject *)element withPoint:(vector_float3)point { return [self addElement:element withBox:(GKBox){point, point}]; }
- (GKOctreeNode *)addElement:(NSObject *)element withBox:(GKBox)box {
    GKOctreeNode *node = [GKOctreeNode new];
    node->_cell = GKCellTreeAdd(_tree, element, box.boxMin, box.boxMax);
    return node;
}
- (NSArray *)elementsAtPoint:(vector_float3)point { return GKCellTreeElementsAtPoint(_tree, point); }
- (NSArray *)elementsInBox:(GKBox)box { return GKCellTreeElements(_tree, box.boxMin, box.boxMax, NO); }
- (BOOL)removeElement:(NSObject *)element { return GKCellTreeRemove(_tree, element, nil); }
- (BOOL)removeElement:(NSObject *)element withNode:(GKOctreeNode *)node { return node->_cell && GKCellTreeRemove(_tree, element, node->_cell); }

@end

@implementation GKRTree {
    id _tree;
}

+ (instancetype)treeWithMaxNumberOfChildren:(NSUInteger)count { return [[self alloc] initWithMaxNumberOfChildren:count]; }
- (instancetype)initWithMaxNumberOfChildren:(NSUInteger)count {
    if ((self = [super init])) {
        _tree = GKRectangleTreeCreate(MIN(count, 1 << 20));
        _queryReserve = 1;
    }
    return self;
}
- (void)addElement:(NSObject *)element boundingRectMin:(vector_float2)minimum boundingRectMax:(vector_float2)maximum splitStrategy:(GKRTreeSplitStrategy)strategy {
    GKRectangleTreeAdd(_tree, element, minimum, maximum, strategy);
}
- (void)removeElement:(NSObject *)element boundingRectMin:(vector_float2)minimum boundingRectMax:(vector_float2)maximum {
    GKRectangleTreeRemove(_tree, element, minimum, maximum);
}
- (NSArray *)elementsInBoundingRectMin:(vector_float2)minimum rectMax:(vector_float2)maximum { return GKRectangleTreeElements(_tree, minimum, maximum); }

@end
