#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LABiometryType.h>
#import <LocalAuthentication/LAEnvironmentMechanism.h>

NS_ASSUME_NONNULL_BEGIN

/// The biometric mechanism of the environment.
API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0))
NS_SWIFT_NAME(LAEnvironment.MechanismBiometry)
NS_SWIFT_SENDABLE
@interface LAEnvironmentMechanismBiometry : LAEnvironmentMechanism

/// The sensor kind.
@property (nonatomic, readonly) LABiometryType biometryType;
/// Whether at least one identity is enrolled.
@property (nonatomic, readonly) BOOL isEnrolled;
/// Whether failed attempts have locked biometry.
@property (nonatomic, readonly) BOOL isLockedOut;
/// A value that changes whenever the enrolled identities change.
@property (nonatomic, readonly) NSData *stateHash;
/// Whether the built-in sensor cannot be reached, for example with the lid closed.
@property (nonatomic, readonly) BOOL builtInSensorInaccessible;

@end

NS_ASSUME_NONNULL_END
