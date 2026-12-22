#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationProviderExtensionLoginManager;
typedef enum ASAuthorizationProviderExtensionAuthenticationMethod ASAuthorizationProviderExtensionAuthenticationMethod API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
extern "C" {
#endif

enum API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) ASAuthorizationProviderExtensionAuthenticationMethod : NSInteger {
    ASAuthorizationProviderExtensionAuthenticationMethodPassword = 1,
    ASAuthorizationProviderExtensionAuthenticationMethodUserSecureEnclaveKey = 2,
    ASAuthorizationProviderExtensionAuthenticationMethodSmartCard API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) = 3,
    ASAuthorizationProviderExtensionAuthenticationMethodOpenID API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, watchos, tvos) = 5
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) ASAuthorizationProviderExtensionRequestOptions : NSUInteger;
typedef enum ASAuthorizationProviderExtensionRequestOptions ASAuthorizationProviderExtensionRequestOptions API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos);

enum ASAuthorizationProviderExtensionRequestOptions : NSUInteger {
    ASAuthorizationProviderExtensionRequestOptionsNone = 0,
    ASAuthorizationProviderExtensionRequestOptionsUserInteractionEnabled = 1 << 0,
    ASAuthorizationProviderExtensionRequestOptionsRegistrationRepair = 1 << 1,
    ASAuthorizationProviderExtensionRequestOptionsRegistrationSharedDeviceKeys API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) = 1 << 2,
    ASAuthorizationProviderExtensionRequestOptionsRegistrationDeviceKeyMigration API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) = 1 << 3,
    ASAuthorizationProviderExtensionRequestOptionsStrongerKeyAvailable API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) = 1 << 4,
    ASAuthorizationProviderExtensionRequestOptionsUserKeyInvalid API_AVAILABLE(macos(14.4)) API_UNAVAILABLE(ios, watchos, tvos) = 1 << 5,
    ASAuthorizationProviderExtensionRequestOptionsSetupAssistant API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos) = 1 << 6,
    ASAuthorizationProviderExtensionRequestOptionsOpenIDFallback API_UNAVAILABLE(macos, ios, watchos, tvos) = 1 << 7
};
enum __attribute__((enum_extensibility(open))) ASAuthorizationProviderExtensionRegistrationResult : NSInteger;
typedef enum ASAuthorizationProviderExtensionRegistrationResult ASAuthorizationProviderExtensionRegistrationResult;

enum API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) ASAuthorizationProviderExtensionRegistrationResult : NSInteger {
    ASAuthorizationProviderExtensionRegistrationResultSuccess = 0,
    ASAuthorizationProviderExtensionRegistrationResultFailed = 1,
    ASAuthorizationProviderExtensionRegistrationResultUserInterfaceRequired = 2,
    ASAuthorizationProviderExtensionRegistrationResultFailedNoRetry = 3
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) ASAuthorizationProviderExtensionSupportedGrantTypes : NSInteger;
typedef enum ASAuthorizationProviderExtensionSupportedGrantTypes ASAuthorizationProviderExtensionSupportedGrantTypes;

enum API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) ASAuthorizationProviderExtensionSupportedGrantTypes : NSInteger {
    ASAuthorizationProviderExtensionSupportedGrantTypesNone = 0,
    ASAuthorizationProviderExtensionSupportedGrantTypesPassword = 1 << 0,
    ASAuthorizationProviderExtensionSupportedGrantTypesJWTBearer = 1 << 1,
    ASAuthorizationProviderExtensionSupportedGrantTypesSAML1_1 __attribute__((swift_name("saml1_1"))) = 1 << 2,
    ASAuthorizationProviderExtensionSupportedGrantTypesSAML2_0 __attribute__((swift_name("saml2_0"))) = 1 << 3,
    ASAuthorizationProviderExtensionSupportedGrantTypesTokenExchange API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, watchos, tvos) = 1 << 4
};
enum __attribute__((enum_extensibility(open))) ASAuthorizationProviderExtensionPlatformSSOProtocolVersion : NSInteger;
typedef enum ASAuthorizationProviderExtensionPlatformSSOProtocolVersion ASAuthorizationProviderExtensionPlatformSSOProtocolVersion;

enum API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) ASAuthorizationProviderExtensionPlatformSSOProtocolVersion : NSInteger {
    ASAuthorizationProviderExtensionPlatformSSOProtocolVersion1_0 = 0,
    ASAuthorizationProviderExtensionPlatformSSOProtocolVersion2_0 = 1
};

API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos)
@protocol ASAuthorizationProviderExtensionRegistrationHandler <NSObject>
- (void)beginDeviceRegistrationUsingLoginManager:(nonnull ASAuthorizationProviderExtensionLoginManager *)loginManager options:(ASAuthorizationProviderExtensionRequestOptions)options completion:(nonnull void (^)(ASAuthorizationProviderExtensionRegistrationResult))completion __attribute__((swift_name("beginDeviceRegistration(loginManager:options:completion:)")));
- (void)beginUserRegistrationUsingLoginManager:(nonnull ASAuthorizationProviderExtensionLoginManager *)loginManager userName:(nullable NSString *)userName authenticationMethod:(ASAuthorizationProviderExtensionAuthenticationMethod)authenticationMethod options:(ASAuthorizationProviderExtensionRequestOptions)options completion:(nonnull void (^)(ASAuthorizationProviderExtensionRegistrationResult))completion __attribute__((swift_name("beginUserRegistration(loginManager:userName:method:options:completion:)")));
@optional
- (void)registrationDidComplete;
- (void)registrationDidCancel API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (ASAuthorizationProviderExtensionSupportedGrantTypes)supportedGrantTypes API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (ASAuthorizationProviderExtensionPlatformSSOProtocolVersion)protocolVersion API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
@property (readonly) NSArray<ASAuthorizationProviderExtensionSigningAlgorithm> *supportedDeviceSigningAlgorithms API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) NSArray<ASAuthorizationProviderExtensionEncryptionAlgorithm> *supportedDeviceEncryptionAlgorithms API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) NSArray<ASAuthorizationProviderExtensionSigningAlgorithm> *supportedUserSecureEnclaveKeySigningAlgorithms API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
- (void)keyWillRotateForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType newKey:(nonnull SecKeyRef)newKey loginManager:(nonnull ASAuthorizationProviderExtensionLoginManager *)loginManager completion:(nonnull void (^)(BOOL))completion API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)displayNamesForGroups:(nonnull NSArray<NSString *> *)groups loginManager:(nonnull ASAuthorizationProviderExtensionLoginManager *)loginManager completion:(nonnull void (^)(NSDictionary<NSString *,NSString *> * _Nonnull))completion API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("displayNames(forGroups:using:completion:)")));
- (void)profilePictureForUserUsingLoginManager:(nonnull ASAuthorizationProviderExtensionLoginManager *)loginManager completion:(nonnull void (^)(NSData * _Nonnull))completion API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
