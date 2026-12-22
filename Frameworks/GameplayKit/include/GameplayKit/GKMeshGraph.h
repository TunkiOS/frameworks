#pragma once
#include <os/availability.h>
#import <GameplayKit/GKGraph.h>
#import <GameplayKit/GKPrimitives.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) GKMeshGraphTriangulationMode : NSUInteger;
typedef enum GKMeshGraphTriangulationMode GKMeshGraphTriangulationMode;

enum GKMeshGraphTriangulationMode : NSUInteger {
    GKMeshGraphTriangulationModeVertices = 1 << 0,
    GKMeshGraphTriangulationModeCenters = 1 << 1,
    GKMeshGraphTriangulationModeEdgeMidpoints = 1 << 2
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKMeshGraph<NodeType : GKGraphNode2D *> : GKGraph
@property (readonly, nonatomic, nonnull) NSArray<GKPolygonObstacle *> *obstacles;
@property (readonly, nonatomic) float bufferRadius;
@property (nonatomic) GKMeshGraphTriangulationMode triangulationMode;
@property (readonly, nonatomic) NSUInteger triangleCount;
+ (nonnull instancetype)graphWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max nodeClass:(nonnull Class)nodeClass;
- (nonnull instancetype)initWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max nodeClass:(nonnull Class)nodeClass;
+ (nonnull instancetype)graphWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max;
- (nonnull instancetype)initWithBufferRadius:(float)bufferRadius minCoordinate:(vector_float2)min maxCoordinate:(vector_float2)max;
- (void)addObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles;
- (void)removeObstacles:(nonnull NSArray<GKPolygonObstacle *> *)obstacles;
- (void)connectNodeUsingObstacles:(nonnull NodeType)node;
- (void)triangulate;
- (GKTriangle)triangleAtIndex:(NSUInteger)index;
- (nonnull Class)classForGenericArgumentAtIndex:(NSUInteger)index;
@end

#ifdef __cplusplus
}
#endif
