#pragma once
#include <os/availability.h>
#import <GameplayKit/GKGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A graph around obstacles. Nodes are at the corners of the obstacles, and connected if nothing is between them.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKObstacleGraph<NodeType : GKGraphNode2D *> : GKGraph
/// The polygons that paths go around.
@property (readonly, nonatomic, nonnull) NSArray<GKPolygonObstacle *> *obstacles;
/// How far paths stay away from the obstacles.
@property (readonly, nonatomic) float bufferRadius;
/// Makes a graph around obstacles.
+ (nonnull instancetype)graphWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius;
/// Makes a graph around obstacles.
- (nonnull instancetype)initWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius;
/// Makes a graph around obstacles, with nodes of a subclass.
+ (nonnull instancetype)graphWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius nodeClass:(nonnull Class)nodeClass;
/// Makes a graph around obstacles, with nodes of a subclass.
- (nonnull instancetype)initWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius nodeClass:(nonnull Class)nodeClass;
/// Adds a node and connects it with all that can be reached from it in a straight line.
- (void)connectNodeUsingObstacles:(nonnull NodeType)node;
/// Adds a node and connects it as if some obstacles weren't there.
- (void)connectNodeUsingObstacles:(nonnull NodeType)node ignoringObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstaclesToIgnore;
/// Adds a node and connects it as if there was no space to keep around some obstacles.
- (void)connectNodeUsingObstacles:(nonnull NodeType)node ignoringBufferRadiusOfObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstaclesBufferRadiusToIgnore;
/// Adds obstacles, with nodes at their corners, and removes the connections that they block.
- (void)addObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles;
/// Removes obstacles with their nodes, and connects what they were between.
- (void)removeObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles;
/// Removes all obstacles with their nodes.
- (void)removeAllObstacles;
/// The nodes at the corners of an obstacle.
- (nonnull NSArray<NodeType> *)nodesForObstacle:(nonnull GKPolygonObstacle *)obstacle;
/// Keeps a connection as it is when obstacles come and go.
- (void)lockConnectionFromNode:(nonnull NodeType)startNode toNode:(nonnull NodeType)endNode;
/// Lets obstacles change a connection again.
- (void)unlockConnectionFromNode:(nonnull NodeType)startNode toNode:(nonnull NodeType)endNode;
/// Whether a connection is kept as it is.
- (BOOL)isConnectionLockedFromNode:(nonnull NodeType)startNode toNode:(nonnull NodeType)endNode;
/// The class that stands for the type parameter of a generic class.
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
