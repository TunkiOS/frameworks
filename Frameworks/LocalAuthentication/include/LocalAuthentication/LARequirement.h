#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class LABiometryFallbackRequirement, LAExtendedRequirement;

/// What a right demands of the user to be authorized.
API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos)
@interface LAAuthenticationRequirement: NSObject

/// The system's standard requirement.
@property (class, readonly) LAAuthenticationRequirement *defaultRequirement;
/// Biometry, with the system's default fallback.
@property (class, readonly) LAAuthenticationRequirement *biometryRequirement;
/// Biometry limited to the identities enrolled now.
@property (class, readonly) LAAuthenticationRequirement *biometryCurrentSetRequirement;
/// Biometry with the given fallback.
+ (instancetype)biometryRequirementWithFallback:(LABiometryFallbackRequirement *)fallback NS_SWIFT_NAME(biometry(fallback:));

@end

/// What to fall back to when biometry cannot be used.
API_AVAILABLE(macos(13.0), ios(16.0)) API_UNAVAILABLE(watchos, tvos)
@interface LABiometryFallbackRequirement: NSObject

/// The system's standard fallback.
@property (class, readonly) LABiometryFallbackRequirement *defaultRequirement;
/// The device passcode.
@property (class, readonly) LABiometryFallbackRequirement *devicePasscodeRequirement;

@end

NS_ASSUME_NONNULL_END
