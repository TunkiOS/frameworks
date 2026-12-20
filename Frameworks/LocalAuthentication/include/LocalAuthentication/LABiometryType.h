#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LAPublicDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// The kind of biometric sensor a device offers.
typedef NS_ENUM(NSInteger, LABiometryType)
{
    /// No biometric sensor is available.
    LABiometryTypeNone API_AVAILABLE(macos(10.13.2), ios(11.2)) = kLABiometryTypeNone,
    /// Former name of ``LABiometryTypeNone``.
    LABiometryNone API_DEPRECATED_WITH_REPLACEMENT("LABiometryTypeNone", macos(10.13, 10.13.2), ios(11.0, 11.2)) = LABiometryTypeNone,
    /// A fingerprint sensor.
    LABiometryTypeTouchID = kLABiometryTypeTouchID,
    /// A face recognition sensor.
    LABiometryTypeFaceID API_AVAILABLE(macos(10.15)) = kLABiometryTypeFaceID,
    /// An iris recognition sensor.
    LABiometryTypeOpticID API_AVAILABLE(visionos(1.0), ios(17.0), macos(14.0)) = kLABiometryTypeOpticID,
} API_AVAILABLE(macos(10.13.2), ios(11.0), watchos(11.0), tvos(18.0), visionos(1.0));

NS_ASSUME_NONNULL_END
