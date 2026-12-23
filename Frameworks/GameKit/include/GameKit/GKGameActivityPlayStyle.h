#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKGameActivityPlayStyle : NSInteger;
typedef enum GKGameActivityPlayStyle GKGameActivityPlayStyle;

/// Whether players play at the same time.
enum API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) GKGameActivityPlayStyle : NSInteger {
    /// It isn't said.
    GKGameActivityPlayStyleUnspecified = 0,
    /// They do.
    GKGameActivityPlayStyleSynchronous = 1,
    /// They don't.
    GKGameActivityPlayStyleAsynchronous = 2
};

#ifdef __cplusplus
}
#endif
