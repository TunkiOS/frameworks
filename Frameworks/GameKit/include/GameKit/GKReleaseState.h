#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) GKReleaseState : NSUInteger;
typedef enum GKReleaseState GKReleaseState;

/// Whether everyone can see something.
enum API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4), visionos(2.4)) GKReleaseState : NSUInteger {
    /// It isn't known.
    GKReleaseStateUnknown,
    /// They can.
    GKReleaseStateReleased,
    /// Only testers can.
    GKReleaseStatePrereleased
};

#ifdef __cplusplus
}
#endif
