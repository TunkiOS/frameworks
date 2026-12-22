#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKGameActivityPlayStyle : NSInteger;
typedef enum GKGameActivityPlayStyle GKGameActivityPlayStyle;

enum API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) GKGameActivityPlayStyle : NSInteger {
    GKGameActivityPlayStyleUnspecified = 0,
    GKGameActivityPlayStyleSynchronous = 1,
    GKGameActivityPlayStyleAsynchronous = 2
};

#ifdef __cplusplus
}
#endif
