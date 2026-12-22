#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKPrimitives.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The cell of a quadtree that an element is in.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKQuadtreeNode : NSObject
/// The rectangle that the cell takes up.
@property (readonly, nonatomic) GKQuad quad;
@end

/// Finds things on a plane by where they are. Each cell is divided into four smaller ones.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKQuadtree<ElementType : NSObject *> : NSObject
/// Makes a tree for a rectangle, whose cells get no smaller than a size.
+ (nonnull instancetype)quadtreeWithBoundingQuad:(GKQuad)quad minimumCellSize:(float)minCellSize;
/// Makes a tree for a rectangle, whose cells get no smaller than a size.
- (nonnull instancetype)initWithBoundingQuad:(GKQuad)quad minimumCellSize:(float)minCellSize __attribute__((objc_designated_initializer));
/// Adds something at a point, and returns the cell it is in.
- (nonnull GKQuadtreeNode *)addElement:(nonnull ElementType)element withPoint:(vector_float2)point;
/// Adds something that takes up a rectangle, and returns the cell it is in.
- (nonnull GKQuadtreeNode *)addElement:(nonnull ElementType)element withQuad:(GKQuad)quad;
/// What is at a point.
- (nonnull NSArray<ElementType> *)elementsAtPoint:(vector_float2)point;
/// What is in a rectangle as a whole.
- (nonnull NSArray<ElementType> *)elementsInQuad:(GKQuad)quad;
/// Looks for an element and removes it. Returns whether it was there.
- (BOOL)removeElement:(nonnull ElementType)element;
/// Removes an element from the cell that it is in, which is faster. Returns whether it was there.
- (BOOL)removeElement:(nonnull ElementType)data withNode:(nonnull GKQuadtreeNode *)node;
@end

#ifdef __cplusplus
}
#endif
