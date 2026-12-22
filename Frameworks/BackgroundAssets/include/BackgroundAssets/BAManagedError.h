#pragma once
#include <os/availability.h>
#import <BackgroundAssets/BackgroundAssets.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of the errors of packs.
__attribute__((visibility("default"))) extern const NSErrorDomain BAManagedErrorDomain API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
/// The pack that an error is about.
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey BAAssetPackIdentifierErrorKey API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
/// The packs that are here although others failed.
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey BASuccessesErrorKey API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
/// The errors of the packs that failed, by their identifiers.
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey BAFailuresErrorKey API_AVAILABLE(ios(27), macos(27), tvos(27), visionos(27)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
enum __attribute__((enum_extensibility(open))) BAManagedErrorCode : NSInteger;
typedef enum BAManagedErrorCode BAManagedErrorCode;

/// What is wrong with a pack.
enum API_AVAILABLE(ios(26), macos(26), tvos(26), visionos(26)) API_UNAVAILABLE(watchos) __attribute__((swift_private)) BAManagedErrorCode : NSInteger {
    /// There is no such pack.
    BAManagedErrorCodeAssetPackNotFound,
    /// No pack has such a file.
    BAManagedErrorCodeFileNotFound,
    /// Some packs couldn't be downloaded.
    BAManagedErrorCodeLocalAvailabilityFailure
};

#ifdef __cplusplus
}
#endif
