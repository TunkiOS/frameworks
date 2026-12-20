#pragma once
#import <Foundation/Foundation.h>
#import <LocalAuthentication/LABiometryType.h>
#import <LocalAuthentication/LACompanionType.h>

NS_ASSUME_NONNULL_BEGIN

/// The biometric part of the authentication domain state.
API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface LADomainStateBiometry : NSObject

/// The sensor kind present.
@property (nonatomic, readonly) LABiometryType biometryType;
/// A value that changes whenever the enrolled biometric identities change.
@property (nonatomic, readonly, nullable) NSData *stateHash;

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

/// The companion-device part of the authentication domain state.
API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface LADomainStateCompanion : NSObject

/// The companion kinds currently usable.
@property (nonatomic, readonly) NSSet<NSNumber *> *availableCompanionTypes NS_REFINED_FOR_SWIFT;
/// A value that changes whenever any companion's state changes.
@property (nonatomic, readonly, nullable) NSData *stateHash;

/// A value that changes whenever the state of the given companion kind changes.
- (NSData * _Nullable)stateHashForCompanionType:(LACompanionType)companionType NS_SWIFT_NAME(stateHash(for:));

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

/// A snapshot of how the user can currently authenticate.
API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos)
@interface LADomainState : NSObject

/// The biometric state.
@property (nonatomic, readonly) LADomainStateBiometry *biometry;
/// The companion-device state.
@property (nonatomic, readonly) LADomainStateCompanion *companion
API_AVAILABLE(macos(15.0), ios(18.0)) API_UNAVAILABLE(watchos, tvos, visionos);
/// A value that changes whenever any part of the state changes.
@property (nonatomic, readonly, nullable) NSData *stateHash;

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
