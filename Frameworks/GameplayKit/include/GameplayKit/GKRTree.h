#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKPrimitives.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKRTreeSplitStrategy : NSInteger;
typedef enum GKRTreeSplitStrategy GKRTreeSplitStrategy;

/// How an R-tree divides a node that has become too full.
enum GKRTreeSplitStrategy : NSInteger {
    /// Into two halves, in the order that things were added.
    GKRTreeSplitStrategyHalve = 0,
    /// Along its longer side.
    GKRTreeSplitStrategyLinear = 1,
    /// So that the parts are as small as possible.
    GKRTreeSplitStrategyQuadratic = 2,
    /// So that the parts share as little space as possible.
    GKRTreeSplitStrategyReduceOverlap = 3
};

/// Finds things on a plane by where they are. The nodes follow the things, so nothing has to be known about the space.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKRTree<ElementType : NSObject *> : NSObject
/// How many results a search makes room for at first. It has no effect here.
@property NSUInteger queryReserve;
/// Makes a tree whose nodes hold a number of things before they are divided.
+ (nonnull instancetype)treeWithMaxNumberOfChildren:(NSUInteger)maxNumberOfChildren;
/// Makes a tree whose nodes hold a number of things before they are divided.
- (nonnull instancetype)initWithMaxNumberOfChildren:(NSUInteger)maxNumberOfChildren __attribute__((objc_designated_initializer));
/// Adds something that takes up a rectangle.
- (void)addElement:(nonnull ElementType)element boundingRectMin:(vector_float2)boundingRectMin boundingRectMax:(vector_float2)boundingRectMax splitStrategy:(GKRTreeSplitStrategy)splitStrategy;
/// Removes something that was added with the same rectangle.
- (void)removeElement:(nonnull ElementType)element boundingRectMin:(vector_float2)boundingRectMin boundingRectMax:(vector_float2)boundingRectMax;
/// What is in a rectangle as a whole.
- (nonnull NSArray<ElementType> *)elementsInBoundingRectMin:(vector_float2)rectMin rectMax:(vector_float2)rectMax;
@end

#ifdef __cplusplus
}
#endif
