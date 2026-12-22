#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKGameActivityState : NSUInteger;
typedef enum GKGameActivityState GKGameActivityState;

/// Whether an activity is going on.
enum __attribute__((swift_name("GKGameActivity.State"))) API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) GKGameActivityState : NSUInteger {
    /// It hasn't started.
    GKGameActivityStateInitialized = 0,
    /// It is.
    GKGameActivityStateActive = 1,
    /// It has stopped for now.
    GKGameActivityStatePaused = 2,
    /// It has ended.
    GKGameActivityStateEnded = 4
};

#ifdef __cplusplus
}
#endif
