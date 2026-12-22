#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef kDRStatusStateKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusPercentCompleteKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusCurrentSpeedKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusCurrentSessionKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusCurrentTrackKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusTotalSessionsKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusTotalTracksKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusEraseTypeKey API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateNone API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStatePreparing API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateVerifying API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateDone API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateFailed API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateSessionOpen API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateTrackOpen API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateTrackWrite API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateTrackClose API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateSessionClose API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateFinishing API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusStateErasing API_AVAILABLE(macos(10.2));
extern const CFStringRef kDRStatusProgressInfoKey API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRStatusProgressCurrentKPS API_AVAILABLE(macos(10.4));
extern const CFStringRef kDRStatusProgressCurrentXFactor API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
