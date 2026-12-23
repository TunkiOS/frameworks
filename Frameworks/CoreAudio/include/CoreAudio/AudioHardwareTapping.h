#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <CoreAudio/AudioHardware.h>

@class CATapDescription;

#ifdef __cplusplus
extern "C" {
#endif

/// Makes a tap, which hears what processes play. Unsupported here.
extern OSStatus AudioHardwareCreateProcessTap(CATapDescription *inDescription, AudioObjectID *outTapID) API_AVAILABLE(macos(14.2)) API_UNAVAILABLE(ios, watchos, tvos);
/// Removes a tap.
extern OSStatus AudioHardwareDestroyProcessTap(AudioObjectID inTapID) API_AVAILABLE(macos(14.2)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
