#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>

@class GKGoal;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKBehavior : NSObject <NSFastEnumeration, NSCopying>
@property (readonly) NSInteger goalCount;
+ (nonnull instancetype)behaviorWithGoal:(nonnull GKGoal *)goal weight:(float)weight;
+ (nonnull instancetype)behaviorWithGoals:(nonnull NSArray<GKGoal *> *)goals;
+ (nonnull instancetype)behaviorWithGoals:(nonnull NSArray<GKGoal *> *)goals andWeights:(nonnull NSArray<NSNumber *> *)weights;
+ (nonnull instancetype)behaviorWithWeightedGoals:(nonnull NSDictionary<GKGoal *,NSNumber *> *)weightedGoals;
- (void)setWeight:(float)weight forGoal:(nonnull GKGoal *)goal;
- (float)weightForGoal:(nonnull GKGoal *)goal;
- (void)removeGoal:(nonnull GKGoal *)goal;
- (void)removeAllGoals;
- (nonnull GKGoal *)objectAtIndexedSubscript:(NSUInteger)idx;
- (void)setObject:(nonnull NSNumber *)weight forKeyedSubscript:(nonnull GKGoal *)goal;
- (nullable NSNumber *)objectForKeyedSubscript:(nonnull GKGoal *)goal;
@end

#ifdef __cplusplus
}
#endif
