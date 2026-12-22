#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <AudioToolbox/AUAudioUnit.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, watchos, visionos)
@interface AUHeadTrackingBinauralRenderer : AUAudioUnit
@property (readonly, getter=isHeadTracking, nonatomic) BOOL headTracking;
@property (readonly, getter=isDisabled, nonatomic) BOOL disabled;
@property (readonly, nonatomic, nullable) NSString *deviceUID;
@end

#endif

#ifdef __cplusplus
}
#endif
