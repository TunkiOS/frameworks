#pragma once
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Policy for an authentication request.
typedef NS_ENUM(NSInteger, LAPolicy) {
    LAPolicyDeviceOwnerAuthenticationWithBiometrics = 1,
    LAPolicyDeviceOwnerAuthentication = 2,
    LAPolicyDeviceOwnerAuthenticationWithWatch = 3,
    LAPolicyDeviceOwnerAuthenticationWithBiometricsOrWatch = 4,
    LAPolicyDeviceOwnerAuthenticationWithWristDetection = 5,
};
/// The available kind of biometric sensor.
typedef NS_ENUM(NSInteger, LABiometryType) {
    LABiometryTypeNone = 0,
    LABiometryTypeTouchID = 1,
    LABiometryTypeFaceID = 2,
    LABiometryTypeOpticID = 4,
};
/// The type of credential supplied by an application.
typedef NS_ENUM(NSInteger, LACredentialType) {
    LACredentialTypeApplicationPassword = 0,
    LACredentialTypeSmartCardPIN = -3,
};
FOUNDATION_EXPORT NSErrorDomain const LAErrorDomain;
typedef NS_ERROR_ENUM(LAErrorDomain, LAError) {
    LAErrorPasscodeNotSet = -5,
};

/// A context for requesting authentication.
@interface LAContext : NSObject
@property (nullable, nonatomic, copy) NSString *localizedFallbackTitle;
@property (nullable, nonatomic, copy) NSString *localizedCancelTitle;
@property (nonatomic, copy) NSString *localizedReason;
@property (nonatomic) NSTimeInterval touchIDAuthenticationAllowableReuseDuration;
@property (nonatomic) BOOL interactionNotAllowed;
@property (readonly, nonatomic) LABiometryType biometryType;
@property (nullable, readonly, nonatomic) NSData *evaluatedPolicyDomainState;
- (BOOL)canEvaluatePolicy:(LAPolicy)policy error:(NSError * _Nullable * _Nullable)error NS_SWIFT_NOTHROW;
- (void)evaluatePolicy:(LAPolicy)policy localizedReason:(NSString *)localizedReason reply:(void (^)(BOOL, NSError * _Nullable))reply;
- (void)invalidate;
- (BOOL)setCredential:(nullable NSData *)credential type:(LACredentialType)type;
- (BOOL)isCredentialSet:(LACredentialType)type;
@end

NS_ASSUME_NONNULL_END

#import "LABiometryType.h"
#import "LAContext.h"
#import "LAError.h"
