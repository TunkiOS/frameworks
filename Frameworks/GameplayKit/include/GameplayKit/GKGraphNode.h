#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGraphNode : NSObject <NSSecureCoding>
@property (readonly, nonatomic) NSArray<GKGraphNode *> * _Nonnull connectedNodes;
- (void)addConnectionsToNodes:(nonnull NSArray<GKGraphNode *> *)nodes bidirectional:(BOOL)bidirectional;
- (void)removeConnectionsToNodes:(nonnull NSArray<GKGraphNode *> *)nodes bidirectional:(BOOL)bidirectional;
- (float)estimatedCostToNode:(nonnull GKGraphNode *)node;
- (float)costToNode:(nonnull GKGraphNode *)node;
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathToNode:(nonnull GKGraphNode *)goalNode;
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathFromNode:(nonnull GKGraphNode *)startNode;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGraphNode2D : GKGraphNode
@property (nonatomic) vector_float2 position;
+ (nonnull instancetype)nodeWithPoint:(vector_float2)point;
- (nonnull instancetype)initWithPoint:(vector_float2)point;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKGraphNode3D : GKGraphNode
@property (nonatomic) vector_float3 position;
+ (nonnull instancetype)nodeWithPoint:(vector_float3)point;
- (nonnull instancetype)initWithPoint:(vector_float3)point;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGridGraphNode : GKGraphNode
@property (readonly, nonatomic) vector_int2 gridPosition;
+ (nonnull instancetype)nodeWithGridPosition:(vector_int2)gridPosition;
- (nonnull instancetype)initWithGridPosition:(vector_int2)gridPosition;
@end

#ifdef __cplusplus
}
#endif
