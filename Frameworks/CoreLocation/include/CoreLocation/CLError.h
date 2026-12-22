#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CLError : NSInteger;
typedef enum CLError CLError;

/// What went wrong.
enum CLError : NSInteger {
    /// It isn't known yet where the device is.
    kCLErrorLocationUnknown = 0,
    /// The user doesn't allow it.
    kCLErrorDenied,
    /// The network can't be reached.
    kCLErrorNetwork,
    /// The compass doesn't work here.
    kCLErrorHeadingFailure,
    /// The user doesn't let regions be watched.
    kCLErrorRegionMonitoringDenied,
    /// The region can't be watched.
    kCLErrorRegionMonitoringFailure,
    /// The region can't be watched yet.
    kCLErrorRegionMonitoringSetupDelayed,
    /// The program will be told late.
    kCLErrorRegionMonitoringResponseDelayed,
    /// There is no such place.
    kCLErrorGeocodeFoundNoResult,
    /// Only a part of the place was found.
    kCLErrorGeocodeFoundPartialResult,
    /// It was cancelled.
    kCLErrorGeocodeCanceled,
    /// Places can't be kept for later.
    kCLErrorDeferredFailed,
    /// Places can't be kept for later, because none are being found.
    kCLErrorDeferredNotUpdatingLocation,
    /// Places can't be kept for later, because they aren't exact enough.
    kCLErrorDeferredAccuracyTooLow,
    /// Places can't be kept for later, because some are left out.
    kCLErrorDeferredDistanceFiltered,
    /// Places are no longer kept for later.
    kCLErrorDeferredCanceled,
    /// Beacons can't be looked for.
    kCLErrorRangingUnavailable,
    /// Looking for beacons failed.
    kCLErrorRangingFailure,
    /// The user said no when they were asked.
    kCLErrorPromptDeclined,
    /// Earlier places can't be had.
    kCLErrorHistoricalLocationError
};
/// A region to use in place of the one that can't be watched.
__attribute__((visibility("default"))) extern NSString *const kCLErrorUserInfoAlternateRegionKey API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(watchos, tvos);

#ifdef __cplusplus
}
#endif
