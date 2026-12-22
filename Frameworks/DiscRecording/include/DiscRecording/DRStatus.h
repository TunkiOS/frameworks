#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AvailabilityMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const DRStatusStateKey API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusPercentCompleteKey API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusCurrentSessionKey API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusCurrentTrackKey API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusTotalSessionsKey API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusTotalTracksKey API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusCurrentSpeedKey API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusEraseTypeKey API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateNone API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStatePreparing API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateVerifying API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateDone API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateFailed API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateSessionOpen API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateTrackOpen API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateTrackWrite API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateTrackClose API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateSessionClose API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateFinishing API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusStateErasing API_AVAILABLE(macos(10.2));
extern NSString *const DRStatusProgressInfoKey API_AVAILABLE(macos(10.4));
extern NSString *const DRStatusProgressCurrentKPS API_AVAILABLE(macos(10.4));
extern NSString *const DRStatusProgressCurrentXFactor API_AVAILABLE(macos(10.4));
extern NSString *const DRErrorStatusKey API_AVAILABLE(macos(10.2));
extern NSString *const DRErrorStatusErrorKey API_AVAILABLE(macos(10.2));
extern NSString *const DRErrorStatusErrorStringKey API_AVAILABLE(macos(10.2));
extern NSString *const DRErrorStatusErrorInfoStringKey API_AVAILABLE(macos(10.4));
extern NSString *const DRErrorStatusSenseKey API_AVAILABLE(macos(10.2));
extern NSString *const DRErrorStatusSenseCodeStringKey API_AVAILABLE(macos(10.2));
extern NSString *const DRErrorStatusAdditionalSenseStringKey API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
