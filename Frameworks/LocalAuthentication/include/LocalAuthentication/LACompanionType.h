#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LAPublicDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// The kind of nearby device that can vouch for the user.
typedef NS_ENUM(NSInteger, LACompanionType)
{
    /// A paired watch.
    LACompanionTypeWatch API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos, visionos) = kLACompanionTypeWatch,
    /// A paired Mac.
    LACompanionTypeMac API_AVAILABLE(ios(18.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos) = kLACompanionTypeMac,
    /// A paired headset.
    LACompanionTypeVision API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos) = kLACompanionTypeVision,
} API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0));

NS_ASSUME_NONNULL_END
