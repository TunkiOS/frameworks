#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKPrimitives.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The cell of an octree that an element is in.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKOctreeNode : NSObject
/// The space that the cell takes up.
@property (readonly) struct GKBox box;
@end

/// Finds things in space by where they are. Each cell is divided into eight smaller ones.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKOctree<ElementType : NSObject *> : NSObject
/// Makes a tree for a space, whose cells get no smaller than a size.
+ (nonnull instancetype)octreeWithBoundingBox:(GKBox)box minimumCellSize:(float)minCellSize;
/// Makes a tree for a space, whose cells get no smaller than a size.
- (nonnull instancetype)initWithBoundingBox:(GKBox)box minimumCellSize:(float)minCellSize;
/// Adds something at a point, and returns the cell it is in.
- (nonnull GKOctreeNode *)addElement:(nonnull ElementType)element withPoint:(vector_float3)point;
/// Adds something that takes up a box, and returns the cell it is in.
- (nonnull GKOctreeNode *)addElement:(nonnull ElementType)element withBox:(GKBox)box;
/// What is at a point.
- (nonnull NSArray<ElementType> *)elementsAtPoint:(vector_float3)point;
/// What is at least partly in a box.
- (nonnull NSArray<ElementType> *)elementsInBox:(GKBox)box;
/// Looks for an element and removes it. Returns whether it was there.
- (BOOL)removeElement:(nonnull ElementType)element;
/// Removes an element from the cell that it is in, which is faster. Returns whether it was there.
- (BOOL)removeElement:(nonnull ElementType)element withNode:(nonnull GKOctreeNode *)node;
@end

#ifdef __cplusplus
}
#endif
