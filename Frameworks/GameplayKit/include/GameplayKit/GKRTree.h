#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <GameplayKit/GKPrimitives.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKRTreeSplitStrategy : NSInteger;
typedef enum GKRTreeSplitStrategy GKRTreeSplitStrategy;

enum GKRTreeSplitStrategy : NSInteger {
    GKRTreeSplitStrategyHalve = 0,
    GKRTreeSplitStrategyLinear = 1,
    GKRTreeSplitStrategyQuadratic = 2,
    GKRTreeSplitStrategyReduceOverlap = 3
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKRTree<ElementType : NSObject *> : NSObject
@property NSUInteger queryReserve;
+ (nonnull instancetype)treeWithMaxNumberOfChildren:(NSUInteger)maxNumberOfChildren;
- (nonnull instancetype)initWithMaxNumberOfChildren:(NSUInteger)maxNumberOfChildren __attribute__((objc_designated_initializer));
- (void)addElement:(nonnull ElementType)element boundingRectMin:(vector_float2)boundingRectMin boundingRectMax:(vector_float2)boundingRectMax splitStrategy:(GKRTreeSplitStrategy)splitStrategy;
- (void)removeElement:(nonnull ElementType)element boundingRectMin:(vector_float2)boundingRectMin boundingRectMax:(vector_float2)boundingRectMax;
- (nonnull NSArray<ElementType> *)elementsInBoundingRectMin:(vector_float2)rectMin rectMax:(vector_float2)rectMax;
@end

#ifdef __cplusplus
}
#endif
