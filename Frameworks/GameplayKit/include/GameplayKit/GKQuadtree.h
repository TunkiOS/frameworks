#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKPrimitives.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKQuadtreeNode : NSObject
@property (readonly, nonatomic) GKQuad quad;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKQuadtree<ElementType : NSObject *> : NSObject
+ (nonnull instancetype)quadtreeWithBoundingQuad:(GKQuad)quad minimumCellSize:(float)minCellSize;
- (nonnull instancetype)initWithBoundingQuad:(GKQuad)quad minimumCellSize:(float)minCellSize __attribute__((objc_designated_initializer));
- (nonnull GKQuadtreeNode *)addElement:(nonnull ElementType)element withPoint:(vector_float2)point;
- (nonnull GKQuadtreeNode *)addElement:(nonnull ElementType)element withQuad:(GKQuad)quad;
- (nonnull NSArray<ElementType> *)elementsAtPoint:(vector_float2)point;
- (nonnull NSArray<ElementType> *)elementsInQuad:(GKQuad)quad;
- (BOOL)removeElement:(nonnull ElementType)element;
- (BOOL)removeElement:(nonnull ElementType)data withNode:(nonnull GKQuadtreeNode *)node;
@end

#ifdef __cplusplus
}
#endif
