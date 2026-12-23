#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A place in a graph. Subclasses say what it costs to go from one to another.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGraphNode : NSObject <NSSecureCoding>
/// The nodes that can be reached from this one in a single step.
@property (readonly, nonatomic) NSArray<GKGraphNode *> * _Nonnull connectedNodes;
/// Makes ways from this node to others, and back if asked to.
- (void)addConnectionsToNodes:(nonnull NSArray<GKGraphNode *> *)nodes bidirectional:(BOOL)bidirectional;
/// Removes the ways from this node to others, and back if asked to.
- (void)removeConnectionsToNodes:(nonnull NSArray<GKGraphNode *> *)nodes bidirectional:(BOOL)bidirectional;
/// A guess of what the whole way to a node costs, which must not be too high. It is 0 unless a subclass overrides it.
- (float)estimatedCostToNode:(nonnull GKGraphNode *)node;
/// What the step to a connected node costs. It is 1 unless a subclass overrides it.
- (float)costToNode:(nonnull GKGraphNode *)node;
/// The nodes on the cheapest way from here, both ends included, or an empty array if there is none.
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathToNode:(nonnull GKGraphNode *)goalNode;
/// The nodes on the cheapest way to here, both ends included, or an empty array if there is none.
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathFromNode:(nonnull GKGraphNode *)startNode;
@end

/// A node at a point on a plane. Steps cost their length.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGraphNode2D : GKGraphNode
/// Where the node is.
@property (nonatomic) vector_float2 position;
/// Makes a node at a point.
+ (nonnull instancetype)nodeWithPoint:(vector_float2)point;
/// Makes a node at a point.
- (nonnull instancetype)initWithPoint:(vector_float2)point;
@end

/// A node at a point in space. Steps cost their length.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKGraphNode3D : GKGraphNode
/// Where the node is.
@property (nonatomic) vector_float3 position;
/// Makes a node at a point.
+ (nonnull instancetype)nodeWithPoint:(vector_float3)point;
/// Makes a node at a point.
- (nonnull instancetype)initWithPoint:(vector_float3)point;
@end

/// A node in a cell of a grid.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGridGraphNode : GKGraphNode
/// The column and row of the cell.
@property (readonly, nonatomic) vector_int2 gridPosition;
/// Makes a node for a cell.
+ (nonnull instancetype)nodeWithGridPosition:(vector_int2)gridPosition;
/// Makes a node for a cell.
- (nonnull instancetype)initWithGridPosition:(vector_int2)gridPosition;
@end

#ifdef __cplusplus
}
#endif
