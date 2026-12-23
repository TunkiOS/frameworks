#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKPolygonObstacle;
@class GKGraphNode;
@class GKGraphNode2D;
@class GKGridGraphNode;

#ifdef __cplusplus
extern "C" {
#endif

/// Places and the ways between them, to find paths in.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGraph : NSObject <NSCopying, NSSecureCoding>
/// All nodes of the graph.
@property (readonly, nonatomic, nullable) NSArray<GKGraphNode *> *nodes;
/// Makes a graph of nodes, with the connections that they have.
+ (nonnull instancetype)graphWithNodes:(nonnull NSArray<GKGraphNode *> *)nodes;
/// Makes a graph of nodes, with the connections that they have.
- (nonnull instancetype)initWithNodes:(nonnull NSArray<GKGraphNode *> *)nodes;
/// Connects a node to the one that costs the least to get to, and adds it to the graph.
- (void)connectNodeToLowestCostNode:(nonnull GKGraphNode *)node bidirectional:(BOOL)bidirectional;
/// Removes nodes and the connections to them.
- (void)removeNodes:(nonnull NSArray<GKGraphNode *> *)nodes;
/// Adds nodes. It connects nothing.
- (void)addNodes:(nonnull NSArray<GKGraphNode *> *)nodes;
/// The nodes on the cheapest way between two, both included, or an empty array if there is none.
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathFromNode:(nonnull GKGraphNode *)startNode toNode:(nonnull GKGraphNode *)endNode;
@end

#ifdef __cplusplus
}
#endif
