#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKErrorDomain API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
enum __attribute__((enum_extensibility(open))) HKErrorCode : NSInteger;
typedef enum HKErrorCode HKErrorCode;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKErrorCode : NSInteger {
    HKUnknownError = 0,
    HKNoError API_DEPRECATED("No longer supported.", ios(8.0, 100000), watchos(2.0, 100000)) = HKUnknownError,
    HKErrorHealthDataUnavailable = 1,
    HKErrorHealthDataRestricted,
    HKErrorInvalidArgument,
    HKErrorAuthorizationDenied,
    HKErrorAuthorizationNotDetermined,
    HKErrorDatabaseInaccessible,
    HKErrorUserCanceled,
    HKErrorAnotherWorkoutSessionStarted API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0)),
    HKErrorUserExitedWorkoutSession API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0)),
    HKErrorRequiredAuthorizationDenied API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0)),
    HKErrorNoData API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)),
    HKErrorWorkoutActivityNotAllowed API_AVAILABLE(ios(17.0), watchos(10.0), macCatalyst(17.0), macos(14.0)),
    HKErrorDataSizeExceeded API_AVAILABLE(ios(17.0), watchos(10.0), macCatalyst(17.0), macos(14.0)),
    HKErrorBackgroundWorkoutSessionNotAllowed API_AVAILABLE(ios(17.0), watchos(10.0), macCatalyst(17.0), macos(14.0)),
    HKErrorNotPermissibleForGuestUserMode API_AVAILABLE(ios(18.0), visionos(2.0))
};
enum __attribute__((enum_extensibility(open))) HKUpdateFrequency : NSInteger;
typedef enum HKUpdateFrequency HKUpdateFrequency;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKUpdateFrequency : NSInteger {
    HKUpdateFrequencyImmediate = 1,
    HKUpdateFrequencyHourly,
    HKUpdateFrequencyDaily,
    HKUpdateFrequencyWeekly
};
enum __attribute__((enum_extensibility(open))) HKAuthorizationStatus : NSInteger;
typedef enum HKAuthorizationStatus HKAuthorizationStatus;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKAuthorizationStatus : NSInteger {
    HKAuthorizationStatusNotDetermined = 0,
    HKAuthorizationStatusSharingDenied,
    HKAuthorizationStatusSharingAuthorized
};
enum __attribute__((enum_extensibility(open))) HKAuthorizationRequestStatus : NSInteger;
typedef enum HKAuthorizationRequestStatus HKAuthorizationRequestStatus;

enum API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0)) HKAuthorizationRequestStatus : NSInteger {
    HKAuthorizationRequestStatusUnknown = 0,
    HKAuthorizationRequestStatusShouldRequest,
    HKAuthorizationRequestStatusUnnecessary
};
__attribute__((visibility("default"))) extern NSSet<NSNumber *> * _Nonnull HKCategoryValueSleepAnalysisAsleepValues(void) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif

#import <HealthKit/HKCategoryValues.h>
#import <HealthKit/HKCharacteristicValues.h>
