#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Security/Security.h>

@class ASAuthorizationProviderExtensionLoginConfiguration;
@class ASAuthorizationProviderExtensionUserLoginConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASAuthorizationProviderExtensionAuthenticationMethod : NSInteger;
typedef enum ASAuthorizationProviderExtensionAuthenticationMethod ASAuthorizationProviderExtensionAuthenticationMethod;
enum ASAuthorizationProviderExtensionAuthenticationMethod : NSInteger;
enum __attribute__((enum_extensibility(open))) ASAuthorizationProviderExtensionKeyType : NSInteger;
typedef enum ASAuthorizationProviderExtensionKeyType ASAuthorizationProviderExtensionKeyType;

enum API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos) ASAuthorizationProviderExtensionKeyType : NSInteger {
    ASAuthorizationProviderExtensionKeyTypeUserDeviceSigning = 1,
    ASAuthorizationProviderExtensionKeyTypeUserDeviceEncryption = 2,
    ASAuthorizationProviderExtensionKeyTypeUserSecureEnclaveKey = 3,
    ASAuthorizationProviderExtensionKeyTypeSharedDeviceSigning API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) = 4,
    ASAuthorizationProviderExtensionKeyTypeSharedDeviceEncryption API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) = 5,
    ASAuthorizationProviderExtensionKeyTypeCurrentDeviceSigning API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) = 10,
    ASAuthorizationProviderExtensionKeyTypeCurrentDeviceEncryption API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) = 11,
    ASAuthorizationProviderExtensionKeyTypeUserSmartCard API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos) = 20
};

API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface ASAuthorizationProviderExtensionLoginManager : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, getter=isDeviceRegistered) BOOL deviceRegistered;
@property (readonly, getter=isUserRegistered) BOOL userRegistered;
@property (readonly, copy, nonatomic, nullable) NSString *registrationToken;
@property (readonly, nonatomic) ASAuthorizationProviderExtensionAuthenticationMethod authenticationMethod API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, copy, nonatomic) NSDictionary *extensionData API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSString *loginUserName API_DEPRECATED("No longer supported.", macos(13.0, 14.0));
@property (readonly, copy, nonatomic, nullable) ASAuthorizationProviderExtensionUserLoginConfiguration *userLoginConfiguration API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
- (BOOL)saveUserLoginConfiguration:(nonnull ASAuthorizationProviderExtensionUserLoginConfiguration *)userLoginConfiguration error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
@property (copy, nonatomic, nullable) NSDictionary *ssoTokens;
@property (readonly, copy, nonatomic, nullable) ASAuthorizationProviderExtensionLoginConfiguration *loginConfiguration;
- (BOOL)saveLoginConfiguration:(nonnull ASAuthorizationProviderExtensionLoginConfiguration *)loginConfiguration error:(NSError * _Nullable * _Nullable)error;
- (void)saveCertificate:(nonnull SecCertificateRef)certificate keyType:(ASAuthorizationProviderExtensionKeyType)keyType __attribute__((swift_name("saveCertificate(_:keyType:)")));
- (nullable SecKeyRef)copyKeyForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType __attribute__((swift_name("key(for:)"))) __attribute__((cf_returns_retained));
- (nullable SecIdentityRef)copyIdentityForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType __attribute__((swift_name("identity(for:)"))) __attribute__((cf_returns_retained));
- (nullable SecKeyRef)beginKeyRotationForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("beginKeyRotation(_:)"))) __attribute__((cf_returns_retained));
- (void)completeKeyRotationForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("completeKeyRotation(_:)")));
- (void)userNeedsReauthenticationWithCompletion:(nonnull void (^)(NSError * _Nullable))completion;
- (void)deviceRegistrationsNeedsRepair;
- (void)userRegistrationsNeedsRepair;
- (void)decryptionKeysNeedRepair API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)resetKeys;
- (void)resetDeviceKeys API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)resetUserSecureEnclaveKey API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)attestKey:(ASAuthorizationProviderExtensionKeyType)keyType clientDataHash:(nonnull NSData *)clientDataHash completion:(nonnull void (^)(NSArray * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_private)) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)attestPendingKey:(ASAuthorizationProviderExtensionKeyType)keyType clientDataHash:(nonnull NSData *)clientDataHash completion:(nonnull void (^)(NSArray * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_private)) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, watchos, tvos);
- (void)presentRegistrationViewControllerWithCompletion:(nonnull void (^)(NSError * _Nullable))completion;
@end

#ifdef __cplusplus
}
#endif
