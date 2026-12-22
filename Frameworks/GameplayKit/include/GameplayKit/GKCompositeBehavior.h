#pragma once
#include <os/availability.h>
#import <GameplayKit/GKBehavior.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A behavior made of other behaviors, each with a weight for all of its goals.
__attribute__((visibility("default")))
@interface GKCompositeBehavior : GKBehavior
/// How many behaviors there are.
@property (readonly) NSInteger behaviorCount;
/// Makes a behavior of others that all have the weight 1.
+ (nonnull instancetype)behaviorWithBehaviors:(nonnull NSArray<GKBehavior *> *)behaviors;
/// Makes a behavior of others and their weights, in the same order.
+ (nonnull instancetype)behaviorWithBehaviors:(nonnull NSArray<GKBehavior *> *)behaviors andWeights:(nonnull NSArray<NSNumber *> *)weights;
/// Changes the weight of a behavior, or adds the behavior if it isn't there.
- (void)setWeight:(float)weight forBehavior:(nonnull GKBehavior *)behavior;
/// The weight of a behavior, or 0 if it isn't there.
- (float)weightForBehavior:(nonnull GKBehavior *)behavior;
/// Takes a behavior out.
- (void)removeBehavior:(nonnull GKBehavior *)behavior;
/// Takes all behaviors out.
- (void)removeAllBehaviors;
/// The item at an index, for subscripts.
- (nonnull GKBehavior *)objectAtIndexedSubscript:(NSUInteger)idx;
/// Sets the weight of a behavior, for subscripts.
- (void)setObject:(nonnull NSNumber *)weight forKeyedSubscript:(nonnull GKBehavior *)behavior;
/// The weight of a behavior, for subscripts, or -1 if it isn't there.
- (nonnull NSNumber *)objectForKeyedSubscript:(nonnull GKBehavior *)behavior;
@end

#ifdef __cplusplus
}
#endif
