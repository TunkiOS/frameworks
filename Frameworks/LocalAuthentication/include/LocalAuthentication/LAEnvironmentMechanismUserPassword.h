#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LAEnvironmentMechanism.h>

NS_ASSUME_NONNULL_BEGIN

/// The passcode or password mechanism of the environment.
API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0))
NS_SWIFT_NAME(LAEnvironment.MechanismUserPassword)
NS_SWIFT_SENDABLE
@interface LAEnvironmentMechanismUserPassword : LAEnvironmentMechanism

/// Whether the user has set a passcode or password.
@property (nonatomic, readonly) BOOL isSet;

@end

NS_ASSUME_NONNULL_END
