#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDeviceHapticsLocality.h>

@class CHHapticEngine;

#ifdef __cplusplus
extern "C" {
#endif

/// Stands for something that goes on until it is stopped.
__attribute__((visibility("default"))) extern const float GCHapticDurationInfinite API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

/// What shakes a device.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCDeviceHaptics : NSObject
/// The parts that can shake.
@property (readonly, copy) NSSet<GCHapticsLocality> * _Nonnull supportedLocalities;
/// Makes an engine that shakes a part, or returns nil.
- (nullable CHHapticEngine *)createEngineWithLocality:(nonnull GCHapticsLocality)locality;
@end

#ifdef __cplusplus
}
#endif
