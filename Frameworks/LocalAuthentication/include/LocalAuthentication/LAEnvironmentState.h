#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LAEnvironmentMechanism.h>
#import <LocalAuthentication/LAEnvironmentMechanismBiometry.h>
#import <LocalAuthentication/LAEnvironmentMechanismCompanion.h>
#import <LocalAuthentication/LAEnvironmentMechanismUserPassword.h>

NS_ASSUME_NONNULL_BEGIN

/// An immutable snapshot of the authentication mechanisms the environment offers.
API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0), visionos(2.0))
NS_SWIFT_NAME(LAEnvironment.State)
NS_SWIFT_SENDABLE
@interface LAEnvironmentState : NSObject<NSCopying>

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

/// The biometric mechanism, or nil when the device has none.
@property (nonatomic, readonly, nullable) LAEnvironmentMechanismBiometry *biometry;
/// The passcode mechanism, or nil when it does not apply.
@property (nonatomic, readonly, nullable) LAEnvironmentMechanismUserPassword *userPassword;
/// The available companion devices.
@property (nonatomic, readonly) NSArray<LAEnvironmentMechanismCompanion *> *companions
API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Every mechanism in the snapshot.
@property (nonatomic, readonly) NSArray<LAEnvironmentMechanism *> *allMechanisms;

@end

NS_ASSUME_NONNULL_END
