#pragma once
#include <os/availability.h>
#import <GameplayKit/GKBehavior.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface GKCompositeBehavior : GKBehavior
@property (readonly) NSInteger behaviorCount;
+ (nonnull instancetype)behaviorWithBehaviors:(nonnull NSArray<GKBehavior *> *)behaviors;
+ (nonnull instancetype)behaviorWithBehaviors:(nonnull NSArray<GKBehavior *> *)behaviors andWeights:(nonnull NSArray<NSNumber *> *)weights;
- (void)setWeight:(float)weight forBehavior:(nonnull GKBehavior *)behavior;
- (float)weightForBehavior:(nonnull GKBehavior *)behavior;
- (void)removeBehavior:(nonnull GKBehavior *)behavior;
- (void)removeAllBehaviors;
- (nonnull GKBehavior *)objectAtIndexedSubscript:(NSUInteger)idx;
- (void)setObject:(nonnull NSNumber *)weight forKeyedSubscript:(nonnull GKBehavior *)behavior;
- (nonnull NSNumber *)objectForKeyedSubscript:(nonnull GKBehavior *)behavior;
@end

#ifdef __cplusplus
}
#endif
