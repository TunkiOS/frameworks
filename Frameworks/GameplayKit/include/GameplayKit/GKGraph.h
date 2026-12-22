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

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKGraph : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic, nullable) NSArray<GKGraphNode *> *nodes;
+ (nonnull instancetype)graphWithNodes:(nonnull NSArray<GKGraphNode *> *)nodes;
- (nonnull instancetype)initWithNodes:(nonnull NSArray<GKGraphNode *> *)nodes;
- (void)connectNodeToLowestCostNode:(nonnull GKGraphNode *)node bidirectional:(BOOL)bidirectional;
- (void)removeNodes:(nonnull NSArray<GKGraphNode *> *)nodes;
- (void)addNodes:(nonnull NSArray<GKGraphNode *> *)nodes;
- (nonnull NSArray<__kindof GKGraphNode *> *)findPathFromNode:(nonnull GKGraphNode *)startNode toNode:(nonnull GKGraphNode *)endNode;
@end

#ifdef __cplusplus
}
#endif
