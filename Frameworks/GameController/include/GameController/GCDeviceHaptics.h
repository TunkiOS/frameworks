#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDeviceHapticsLocality.h>

@class CHHapticEngine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const float GCHapticDurationInfinite API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCDeviceHaptics : NSObject
@property (readonly, copy) NSSet<GCHapticsLocality> * _Nonnull supportedLocalities;
- (nullable CHHapticEngine *)createEngineWithLocality:(nonnull GCHapticsLocality)locality;
@end

#ifdef __cplusplus
}
#endif
