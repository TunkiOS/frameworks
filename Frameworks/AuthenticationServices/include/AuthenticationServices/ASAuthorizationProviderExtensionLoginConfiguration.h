#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationProviderExtensionLoginManager;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface ASAuthorizationProviderExtensionKerberosMapping : NSObject
@property (copy, nonatomic, nullable) NSString *ticketKeyPath;
@property (copy, nonatomic, nullable) NSString *messageBufferKeyName;
@property (copy, nonatomic, nullable) NSString *realmKeyName;
@property (copy, nonatomic, nullable) NSString *serviceNameKeyName;
@property (copy, nonatomic, nullable) NSString *clientNameKeyName;
@property (copy, nonatomic, nullable) NSString *encryptionKeyTypeKeyName;
@property (copy, nonatomic, nullable) NSString *sessionKeyKeyName;
@end

enum __attribute__((enum_extensibility(open))) ASAuthorizationProviderExtensionFederationType : NSInteger;
typedef enum ASAuthorizationProviderExtensionFederationType ASAuthorizationProviderExtensionFederationType API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, watchos, tvos);

enum __attribute__((swift_name("ASAuthorizationProviderExtensionLoginConfiguration.FederationType"))) ASAuthorizationProviderExtensionFederationType : NSInteger {
    ASAuthorizationProviderExtensionFederationTypeNone = 0,
    ASAuthorizationProviderExtensionFederationTypeWSTrust = 1,
    ASAuthorizationProviderExtensionFederationTypeDynamicWSTrust = 2,
    ASAuthorizationProviderExtensionFederationTypeOpenID API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, watchos, tvos) = 3,
    ASAuthorizationProviderExtensionFederationTypeDynamicOpenID API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, watchos, tvos) = 4
};
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicy : NSUInteger;
typedef enum ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicy ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicy;

enum __attribute__((swift_name("ASAuthorizationProviderExtensionLoginConfiguration.UserSecureEnclaveKeyBiometricPolicy"))) ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicy : NSUInteger {
    ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicyNone = 0,
    ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicyTouchIDOrWatchCurrentSet = 1 << 0,
    ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicyTouchIDOrWatchAny = 1 << 1,
    ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicyReuseDuringUnlock = 1 << 2,
    ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicyPasswordFallback = 1 << 3
};
typedef NSNumber *ASAuthorizationProviderExtensionEncryptionAlgorithm API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_wrapper(struct)));
__attribute__((visibility("default"))) extern const ASAuthorizationProviderExtensionEncryptionAlgorithm ASAuthorizationProviderExtensionEncryptionAlgorithmECDHE_A256GCM API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("ecdhe_A256GCM")));
__attribute__((visibility("default"))) extern const ASAuthorizationProviderExtensionEncryptionAlgorithm ASAuthorizationProviderExtensionEncryptionAlgorithmHPKE_P256_SHA256_AES_GCM_256 API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("hpke_P256_SHA256_AES_GCM_256")));
__attribute__((visibility("default"))) extern const ASAuthorizationProviderExtensionEncryptionAlgorithm ASAuthorizationProviderExtensionEncryptionAlgorithmHPKE_P384_SHA384_AES_GCM_256 API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("hpke_P384_SHA384_AES_GCM_256")));
__attribute__((visibility("default"))) extern const ASAuthorizationProviderExtensionEncryptionAlgorithm ASAuthorizationProviderExtensionEncryptionAlgorithmHPKE_Curve25519_SHA256_ChachaPoly API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("hpke_Curve25519_SHA256_ChachaPoly")));
typedef NSNumber *ASAuthorizationProviderExtensionSigningAlgorithm API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_wrapper(struct)));
__attribute__((visibility("default"))) extern const ASAuthorizationProviderExtensionSigningAlgorithm ASAuthorizationProviderExtensionSigningAlgorithmES256 API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("es256")));
__attribute__((visibility("default"))) extern const ASAuthorizationProviderExtensionSigningAlgorithm ASAuthorizationProviderExtensionSigningAlgorithmES384 API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("es384")));
__attribute__((visibility("default"))) extern const ASAuthorizationProviderExtensionSigningAlgorithm ASAuthorizationProviderExtensionSigningAlgorithmEd25519 API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, watchos, tvos) __attribute__((swift_name("ed25519")));

API_AVAILABLE(macos(13.0)) API_UNAVAILABLE(ios, watchos, tvos)
@interface ASAuthorizationProviderExtensionLoginConfiguration : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithClientID:(nonnull NSString *)clientID issuer:(nonnull NSString *)issuer tokenEndpointURL:(nonnull NSURL *)tokenEndpointURL jwksEndpointURL:(nonnull NSURL *)jwksEndpointURL audience:(nullable NSString *)audience;
+ (void)configurationWithOpenIDConfigurationURL:(nonnull NSURL *)openIDConfigurationURL clientID:(nonnull NSString *)clientID issuer:(nullable NSString *)issuer completion:(nonnull void (^)(ASAuthorizationProviderExtensionLoginConfiguration * _Nullable __strong, NSError * _Nullable))completion __attribute__((swift_name("configuration(openIDConfigurationURL:clientID:issuer:completion:)")));
@property (copy, nonatomic, nullable) NSString *invalidCredentialPredicate;
@property (copy, nonatomic, nullable) NSString *accountDisplayName;
@property (readonly, copy, nonatomic) NSString * _Nonnull clientID;
@property (readonly, copy, nonatomic) NSString * _Nonnull issuer;
@property (copy, nonatomic) NSString * _Nonnull audience;
@property (copy, nonatomic) NSURL * _Nonnull tokenEndpointURL;
@property (copy, nonatomic) NSURL * _Nonnull jwksEndpointURL;
@property (copy, nonatomic) NSArray *jwksTrustedRootCertificates __attribute__((swift_private)) API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSData *deviceContext API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic) ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicy userSecureEnclaveKeyBiometricPolicy API_AVAILABLE(macos(14.4)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) NSURL * _Nonnull nonceEndpointURL;
@property (copy, nonatomic) NSString * _Nonnull nonceResponseKeypath;
@property (copy, nonatomic) NSString * _Nonnull serverNonceClaimName;
@property (copy, nonatomic) NSArray<NSURLQueryItem *> * _Nonnull customNonceRequestValues;
@property (copy, nonatomic) NSNumber *serverNonceExpirationTime API_AVAILABLE(macos(27.2)) API_UNAVAILABLE(ios, tvos, watchos);
- (BOOL)setCustomAssertionRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error;
- (BOOL)setCustomAssertionRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error;
@property (copy, nonatomic) NSString * _Nonnull additionalScopes;
@property (copy, nonatomic, nullable) NSString *additionalAuthorizationScopes API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic) BOOL includePlatformSSOAuthorizationScopes API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic) BOOL includePreviousRefreshTokenInLoginRequest;
@property (copy, nonatomic) NSString * _Nonnull previousRefreshTokenClaimName;
@property (copy, nonatomic, nullable) NSString *customRequestJWTParameterName API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) NSArray<NSURLQueryItem *> * _Nonnull customLoginRequestValues;
- (BOOL)setCustomLoginRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error;
- (BOOL)setCustomLoginRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error;
@property (copy, nonatomic, nullable) NSString *uniqueIdentifierClaimName API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSString *groupRequestClaimName API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSString *groupResponseClaimName API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) NSArray<ASAuthorizationProviderExtensionKerberosMapping *> * _Nonnull kerberosTicketMappings;
@property (copy, nonatomic, nullable) NSURL *refreshEndpointURL API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) NSArray<NSURLQueryItem *> *customRefreshRequestValues API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
- (BOOL)setCustomRefreshRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (BOOL)setCustomRefreshRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
@property (nonatomic) ASAuthorizationProviderExtensionFederationType federationType API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic) ASAuthorizationProviderExtensionFederationType fallbackFederationType API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSString *federationRequestURN API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSURL *federationMEXURL API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSURL *federationUserPreauthenticationURL API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSString *federationMEXURLKeypath API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSString *federationPredicate API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) NSArray<NSURLQueryItem *> *customFederationUserPreauthenticationRequestValues API_AVAILABLE(macos(13.3)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) NSURL *authorizationURL API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) NSString *authorizationURLKeypath API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (assign, nonatomic, nullable) SecKeyRef loginRequestEncryptionPublicKey API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSData *loginRequestEncryptionAPVPrefix API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) ASAuthorizationProviderExtensionEncryptionAlgorithm loginRequestEncryptionAlgorithm API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSData *loginRequestHPKEPreSharedKey API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSData *loginRequestHPKEPreSharedKeyID API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSURL *keyEndpointURL API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic) NSArray<NSURLQueryItem *> *customKeyExchangeRequestValues API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
- (BOOL)setCustomKeyExchangeRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (BOOL)setCustomKeyExchangeRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
@property (copy, nonatomic) NSArray<NSURLQueryItem *> *customKeyRequestValues API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, tvos, watchos);
- (BOOL)setCustomKeyRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
- (BOOL)setCustomKeyRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(14.0)) API_UNAVAILABLE(ios, watchos, tvos);
@property (copy, nonatomic, nullable) NSData *hpkePreSharedKey API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (copy, nonatomic, nullable) NSData *hpkePreSharedKeyID API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@property (nonatomic, nullable) SecKeyRef hpkeAuthPublicKey API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
