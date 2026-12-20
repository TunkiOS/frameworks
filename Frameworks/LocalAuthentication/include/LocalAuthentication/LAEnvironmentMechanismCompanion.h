#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LAEnvironmentMechanism.h>
#import <LocalAuthentication/LACompanionType.h>

NS_ASSUME_NONNULL_BEGIN

/// A companion device that can vouch for the user.
API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0))
NS_SWIFT_NAME(LAEnvironment.MechanismCompanion)
NS_SWIFT_SENDABLE
@interface LAEnvironmentMechanismCompanion : LAEnvironmentMechanism

/// The kind of companion device.
@property (nonatomic, readonly) LACompanionType type;
/// A value that changes whenever the companion's state changes.
@property (nonatomic, readonly, nullable) NSData *stateHash;

@end

NS_ASSUME_NONNULL_END
