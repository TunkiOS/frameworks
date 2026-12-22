#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain BAManagedErrorDomain API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey BAAssetPackIdentifierErrorKey API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey BASuccessesErrorKey API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey BAFailuresErrorKey API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
enum __attribute__((enum_extensibility(open))) BAManagedErrorCode : NSInteger;
typedef enum BAManagedErrorCode BAManagedErrorCode;

enum API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private)) BAManagedErrorCode : NSInteger {
    BAManagedErrorCodeAssetPackNotFound,
    BAManagedErrorCodeFileNotFound,
    BAManagedErrorCodeLocalAvailabilityFailure
};

#ifdef __cplusplus
}
#endif
