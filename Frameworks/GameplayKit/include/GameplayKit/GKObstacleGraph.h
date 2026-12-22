#pragma once
#include <os/availability.h>
#import <GameplayKit/GKGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKObstacleGraph<NodeType : GKGraphNode2D *> : GKGraph
@property (readonly, nonatomic, nonnull) NSArray<GKPolygonObstacle *> *obstacles;
@property (readonly, nonatomic) float bufferRadius;
+ (nonnull instancetype)graphWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius;
- (nonnull instancetype)initWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius;
+ (nonnull instancetype)graphWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius nodeClass:(nonnull Class)nodeClass;
- (nonnull instancetype)initWithObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles bufferRadius:(float)bufferRadius nodeClass:(nonnull Class)nodeClass;
- (void)connectNodeUsingObstacles:(nonnull NodeType)node;
- (void)connectNodeUsingObstacles:(nonnull NodeType)node ignoringObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstaclesToIgnore;
- (void)connectNodeUsingObstacles:(nonnull NodeType)node ignoringBufferRadiusOfObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstaclesBufferRadiusToIgnore;
- (void)addObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles;
- (void)removeObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles;
- (void)removeAllObstacles;
- (nonnull NSArray<NodeType> *)nodesForObstacle:(nonnull GKPolygonObstacle *)obstacle;
- (void)lockConnectionFromNode:(nonnull NodeType)startNode toNode:(nonnull NodeType)endNode;
- (void)unlockConnectionFromNode:(nonnull NodeType)startNode toNode:(nonnull NodeType)endNode;
- (BOOL)isConnectionLockedFromNode:(nonnull NodeType)startNode toNode:(nonnull NodeType)endNode;
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
