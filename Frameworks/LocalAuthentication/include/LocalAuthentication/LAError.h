#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LAPublicDefines.h>

/// The error domain of every error this framework reports.
extern NSString *const __nonnull LAErrorDomain
API_AVAILABLE(macos(10.11), ios(8.3), watchos(3.0)) API_UNAVAILABLE(tvos);

/// Reasons an authentication request can fail.
typedef NS_ENUM(NSInteger, LAError)
{
    /// The user could not be verified.
    LAErrorAuthenticationFailed = kLAErrorAuthenticationFailed,
    /// The user dismissed the prompt.
    LAErrorUserCancel = kLAErrorUserCancel,
    /// The user asked to use the fallback method instead.
    LAErrorUserFallback = kLAErrorUserFallback,
    /// The system ended the request, for instance for another app.
    LAErrorSystemCancel = kLAErrorSystemCancel,
    /// The device has no passcode.
    LAErrorPasscodeNotSet = kLAErrorPasscodeNotSet,
    /// Former name of ``LAErrorBiometryNotAvailable``.
    LAErrorTouchIDNotAvailable NS_ENUM_DEPRECATED(10_10, 10_13, 8_0, 11_0, "use LAErrorBiometryNotAvailable") = kLAErrorTouchIDNotAvailable,
    /// Former name of ``LAErrorBiometryNotEnrolled``.
    LAErrorTouchIDNotEnrolled NS_ENUM_DEPRECATED(10_10, 10_13, 8_0, 11_0, "use LAErrorBiometryNotEnrolled") = kLAErrorTouchIDNotEnrolled,
    /// Former name of ``LAErrorBiometryLockout``.
    LAErrorTouchIDLockout NS_ENUM_DEPRECATED(10_11, 10_13, 9_0, 11_0, "use LAErrorBiometryLockout")
        __WATCHOS_DEPRECATED(3.0, 4.0, "use LAErrorBiometryLockout") __TVOS_DEPRECATED(10.0, 11.0, "use LAErrorBiometryLockout") = kLAErrorTouchIDLockout,
    /// The app itself invalidated the context.
    LAErrorAppCancel API_AVAILABLE(macos(10.11), ios(9.0)) = kLAErrorAppCancel,
    /// The context was invalidated and can no longer be used.
    LAErrorInvalidContext API_AVAILABLE(macos(10.11), ios(9.0)) = kLAErrorInvalidContext,
    /// No biometric sensor can be used.
    LAErrorBiometryNotAvailable API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(watchos, tvos) = kLAErrorBiometryNotAvailable,
    /// No biometric identity is enrolled.
    LAErrorBiometryNotEnrolled API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(watchos, tvos) = kLAErrorBiometryNotEnrolled,
    /// Too many failed attempts locked biometry.
    LAErrorBiometryLockout API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(watchos, tvos) = kLAErrorBiometryLockout,
    /// Authentication needed interaction that the context forbids.
    LAErrorNotInteractive API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) API_UNAVAILABLE(tvos) = kLAErrorNotInteractive,
    /// Former name of ``LAErrorCompanionNotAvailable``.
    LAErrorWatchNotAvailable API_DEPRECATED_WITH_REPLACEMENT("LAErrorCompanionNotAvailable", macos(10.15, 15.0)) API_UNAVAILABLE(ios, watchos, tvos) = kLAErrorWatchNotAvailable,
    /// No companion device can be used.
    LAErrorCompanionNotAvailable API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(watchos, tvos, visionos) = kLAErrorCompanionNotAvailable,
    /// The external biometric device is not paired.
    LAErrorBiometryNotPaired API_AVAILABLE(macos(11.2)) API_UNAVAILABLE(ios, watchos, tvos) = kLAErrorBiometryNotPaired,
    /// The external biometric device is not connected.
    LAErrorBiometryDisconnected API_AVAILABLE(macos(11.2)) API_UNAVAILABLE(ios, watchos, tvos) = kLAErrorBiometryDisconnected,
    /// The supplied dimensions are not valid.
    LAErrorInvalidDimensions
    API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, tvos) = kLAErrorInvalidDimensions,
} API_AVAILABLE(macos(10.10), ios(8.0), watchos(3.0)) API_UNAVAILABLE(tvos);
