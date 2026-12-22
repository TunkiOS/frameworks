#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) GKReleaseState : NSUInteger;
typedef enum GKReleaseState GKReleaseState;

enum API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4), visionos(2.4)) GKReleaseState : NSUInteger {
    GKReleaseStateUnknown,
    GKReleaseStateReleased,
    GKReleaseStatePrereleased
};

#ifdef __cplusplus
}
#endif
