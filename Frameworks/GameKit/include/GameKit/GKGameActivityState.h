#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKGameActivityState : NSUInteger;
typedef enum GKGameActivityState GKGameActivityState;

enum __attribute__((swift_name("GKGameActivity.State"))) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) GKGameActivityState : NSUInteger {
    GKGameActivityStateInitialized = 0,
    GKGameActivityStateActive = 1,
    GKGameActivityStatePaused = 2,
    GKGameActivityStateEnded = 4
};

#ifdef __cplusplus
}
#endif
