#pragma once
#include <os/availability.h>
#import <GameplayKit/GKStrategist.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Finds a good move by playing games at random to their end.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKMonteCarloStrategist : NSObject <GKStrategist>
/// How many games to play for a move. It is 15 at first.
@property (assign, nonatomic) NSUInteger budget;
/// How much to try moves that were seldom tried, over those that did well. It is 4 at first.
@property (assign, nonatomic) NSUInteger explorationParameter;
@end

#ifdef __cplusplus
}
#endif
