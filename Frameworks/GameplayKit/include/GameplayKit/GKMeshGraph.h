#pragma once
#include <os/availability.h>
#import <GameplayKit/GKGraph.h>
#import <GameplayKit/GKPrimitives.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) GKMeshGraphTriangulationMode : NSUInteger;
typedef enum GKMeshGraphTriangulationMode GKMeshGraphTriangulationMode;

/// Where a mesh graph puts nodes in its triangles.
enum GKMeshGraphTriangulationMode : NSUInteger {
    /// At their corners.
    GKMeshGraphTriangulationModeVertices = 1 << 0,
    /// In their centers.
    GKMeshGraphTriangulationModeCenters = 1 << 1,
    /// In the middle of their edges.
    GKMeshGraphTriangulationModeEdgeMidpoints = 1 << 2
};

/// A graph over the space between obstacles, which is divided into triangles.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKMeshGraph<NodeType : GKGraphNode2D *> : GKGraph
/// What the triangles leave out.
@property (readonly, nonatomic, nonnull) NSArray<GKPolygonObstacle *> *obstacles;
/// How far nodes stay away from obstacles.
@property (readonly, nonatomic) float bufferRadius;
/// Where the nodes are, for the next time the space is divided. At first they are at the corners.
@property (nonatomic) GKMeshGraphTriangulationMode triangulationMode;
/// How many triangles the space was divided into.
@property (readonly, nonatomic) NSUInteger triangleCount;
/// Makes a graph of a rectangle, with nodes of a subclass.
+ (nonnull instancetype)graphWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max nodeClass:(nonnull Class)nodeClass;
/// Makes a graph of a rectangle, with nodes of a subclass.
- (nonnull instancetype)initWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max nodeClass:(nonnull Class)nodeClass;
/// Makes a graph of the rectangle between two corners.
+ (nonnull instancetype)graphWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max;
/// Makes a graph of the rectangle between two corners.
- (nonnull instancetype)initWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max;
/// Adds obstacles, for the next time the space is divided.
- (void)addObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles;
/// Removes obstacles, for the next time the space is divided.
- (void)removeObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles;
/// Adds a node and connects it with those of the triangle that it is in.
- (void)connectNodeUsingObstacles:(nonnull NodeType)node;
/// Divides the space around the obstacles into triangles, and makes the nodes anew.
- (void)triangulate;
/// One of the triangles.
- (GKTriangle)triangleAtIndex:(NSUInteger)index;
/// The class that stands for the type parameter of a generic class.
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
