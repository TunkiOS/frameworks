#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Identifies errors returned by DeviceCheck.
extern NSErrorDomain const DCErrorDomain API_AVAILABLE(ios(11.0), macos(10.15), tvos(11.0), watchos(9.0));

/// Failures in device token generation and app attestation.
typedef NS_ERROR_ENUM(DCErrorDomain, DCError) {
    /// The service encountered an unspecified system failure.
    DCErrorUnknownSystemFailure = 0,
    /// The service is unavailable on this device.
    DCErrorFeatureUnsupported = 1,
    /// The caller supplied invalid input.
    DCErrorInvalidInput = 2,
    /// The key could not be used for the request.
    DCErrorInvalidKey = 3,
    /// The remote service could not be reached.
    DCErrorServerUnavailable = 4,
} API_AVAILABLE(ios(11.0), macos(10.15), tvos(11.0), watchos(9.0));

NS_ASSUME_NONNULL_END
