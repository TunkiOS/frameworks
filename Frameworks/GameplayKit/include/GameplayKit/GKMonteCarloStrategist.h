#pragma once
#include <os/availability.h>
#import <GameplayKit/GKStrategist.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface GKMonteCarloStrategist : NSObject <GKStrategist>
@property (assign, nonatomic) NSUInteger budget;
@property (assign, nonatomic) NSUInteger explorationParameter;
@end

#ifdef __cplusplus
}
#endif
