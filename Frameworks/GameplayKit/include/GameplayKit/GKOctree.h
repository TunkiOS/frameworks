#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKPrimitives.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKOctreeNode : NSObject
@property (readonly) struct GKBox box;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKOctree<ElementType : NSObject *> : NSObject
+ (nonnull instancetype)octreeWithBoundingBox:(GKBox)box minimumCellSize:(float)minCellSize;
- (nonnull instancetype)initWithBoundingBox:(GKBox)box minimumCellSize:(float)minCellSize;
- (nonnull GKOctreeNode *)addElement:(nonnull ElementType)element withPoint:(vector_float3)point;
- (nonnull GKOctreeNode *)addElement:(nonnull ElementType)element withBox:(GKBox)box;
- (nonnull NSArray<ElementType> *)elementsAtPoint:(vector_float3)point;
- (nonnull NSArray<ElementType> *)elementsInBox:(GKBox)box;
- (BOOL)removeElement:(nonnull ElementType)element;
- (BOOL)removeElement:(nonnull ElementType)element withNode:(nonnull GKOctreeNode *)node;
@end

#ifdef __cplusplus
}
#endif
