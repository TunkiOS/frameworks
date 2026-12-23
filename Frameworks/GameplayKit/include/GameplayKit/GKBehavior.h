#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKGoal;

#ifdef __cplusplus
extern "C" {
#endif

/// Goals with weights, which together decide how an agent moves.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKBehavior : NSObject <NSFastEnumeration, NSCopying>
/// How many goals there are.
@property (readonly) NSInteger goalCount;
/// Makes a behavior with one goal.
+ (nonnull instancetype)behaviorWithGoal:(nonnull GKGoal *)goal weight:(float)weight;
/// Makes a behavior with goals that all have the weight 1.
+ (nonnull instancetype)behaviorWithGoals:(nonnull NSArray<GKGoal *> *)goals;
/// Makes a behavior with goals and their weights, in the same order.
+ (nonnull instancetype)behaviorWithGoals:(nonnull NSArray<GKGoal *> *)goals andWeights:(nonnull NSArray<NSNumber *> *)weights;
/// Makes a behavior from a dictionary of weights by goal.
+ (nonnull instancetype)behaviorWithWeightedGoals:(nonnull NSDictionary<GKGoal *,NSNumber *> *)weightedGoals;
/// Changes the weight of a goal, or adds the goal if it isn't there.
- (void)setWeight:(float)weight forGoal:(nonnull GKGoal *)goal;
/// The weight of a goal, or 0 if it isn't there.
- (float)weightForGoal:(nonnull GKGoal *)goal;
/// Takes a goal out.
- (void)removeGoal:(nonnull GKGoal *)goal;
/// Takes all goals out.
- (void)removeAllGoals;
/// The item at an index, for subscripts.
- (nonnull GKGoal *)objectAtIndexedSubscript:(NSUInteger)idx;
/// Sets the weight of a goal, for subscripts.
- (void)setObject:(nonnull NSNumber *)weight forKeyedSubscript:(nonnull GKGoal *)goal;
/// The weight of a goal, for subscripts, or nil if it isn't there.
- (nullable NSNumber *)objectForKeyedSubscript:(nonnull GKGoal *)goal;
@end

#ifdef __cplusplus
}
#endif
