// Placeholder bodies for what AuthenticationServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AuthenticationServices/AuthenticationServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AuthenticationServices: %s is not implemented\n", name);
    abort();
}

NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> * _Nonnull ASAuthorizationAllSupportedPublicKeyCredentialDescriptorTransports(void) { Stop(__func__); }

@implementation ASAuthorization
- (id<ASAuthorizationProvider>)provider { Stop(__func__); }
- (id<ASAuthorizationCredential>)credential { Stop(__func__); }
@end

@implementation ASAuthorizationAppleIDButton
+ (nonnull instancetype)buttonWithType:(ASAuthorizationAppleIDButtonType)type style:(ASAuthorizationAppleIDButtonStyle)style { Stop(__func__); }
- (nonnull instancetype)initWithAuthorizationButtonType:(ASAuthorizationAppleIDButtonType)type authorizationButtonStyle:(ASAuthorizationAppleIDButtonStyle)style { Stop(__func__); }
- (CGFloat)cornerRadius { Stop(__func__); }
- (void)setCornerRadius:(CGFloat)value { Stop(__func__); }
@end

@implementation ASAuthorizationAppleIDCredential
- (NSString *)user { Stop(__func__); }
- (NSString *)state { Stop(__func__); }
- (NSArray<ASAuthorizationScope> *)authorizedScopes { Stop(__func__); }
- (NSData *)authorizationCode { Stop(__func__); }
- (NSData *)identityToken { Stop(__func__); }
- (NSString *)email { Stop(__func__); }
- (NSPersonNameComponents *)fullName { Stop(__func__); }
- (ASUserDetectionStatus)realUserStatus { Stop(__func__); }
- (ASUserAgeRange)userAgeRange { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASAuthorizationAppleIDProvider
- (nonnull ASAuthorizationAppleIDRequest *)createRequest { Stop(__func__); }
- (void)getCredentialStateForUserID:(nonnull NSString *)userID completion:(nonnull void (^)(ASAuthorizationAppleIDProviderCredentialState, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation ASAuthorizationAppleIDRequest
- (NSString *)user { Stop(__func__); }
- (void)setUser:(NSString *)value { Stop(__func__); }
@end

@implementation ASAuthorizationController
- (NSArray<ASAuthorizationRequest *> *)authorizationRequests { Stop(__func__); }
- (id<ASAuthorizationControllerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<ASAuthorizationControllerDelegate>)value { Stop(__func__); }
- (id<ASAuthorizationControllerPresentationContextProviding>)presentationContextProvider { Stop(__func__); }
- (void)setPresentationContextProvider:(id<ASAuthorizationControllerPresentationContextProviding>)value { Stop(__func__); }
- (nonnull instancetype)initWithAuthorizationRequests:(nonnull NSArray<ASAuthorizationRequest *> *)authorizationRequests { Stop(__func__); }
- (void)performRequests { Stop(__func__); }
- (void)performRequestsWithOptions:(ASAuthorizationControllerRequestOptions)options { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation ASAuthorizationOpenIDRequest
- (NSArray<ASAuthorizationScope> *)requestedScopes { Stop(__func__); }
- (void)setRequestedScopes:(NSArray<ASAuthorizationScope> *)value { Stop(__func__); }
- (NSString *)state { Stop(__func__); }
- (void)setState:(NSString *)value { Stop(__func__); }
- (NSString *)nonce { Stop(__func__); }
- (void)setNonce:(NSString *)value { Stop(__func__); }
- (ASAuthorizationOpenIDOperation)requestedOperation { Stop(__func__); }
- (void)setRequestedOperation:(ASAuthorizationOpenIDOperation)value { Stop(__func__); }
@end

@implementation ASAuthorizationPasswordProvider
- (nonnull ASAuthorizationPasswordRequest *)createRequest { Stop(__func__); }
@end

@implementation ASAuthorizationPasswordRequest
@end

@implementation ASAuthorizationPlatformPublicKeyCredentialAssertion
- (ASAuthorizationPublicKeyCredentialAttachment)attachment { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput *)largeBlob { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFAssertionOutput *)prf { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSData *)rawClientDataJSON { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (NSData *)rawAuthenticatorData { Stop(__func__); }
- (NSData *)userID { Stop(__func__); }
- (NSData *)signature { Stop(__func__); }
@end

@implementation ASAuthorizationPlatformPublicKeyCredentialAssertionRequest
- (NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> *)allowedCredentials { Stop(__func__); }
- (void)setAllowedCredentials:(NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialLargeBlobAssertionInput *)largeBlob { Stop(__func__); }
- (void)setLargeBlob:(ASAuthorizationPublicKeyCredentialLargeBlobAssertionInput *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFAssertionInput *)prf { Stop(__func__); }
- (void)setPrf:(ASAuthorizationPublicKeyCredentialPRFAssertionInput *)value { Stop(__func__); }
- (NSData *)challenge { Stop(__func__); }
- (void)setChallenge:(NSData *)value { Stop(__func__); }
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (void)setRelyingPartyIdentifier:(NSString *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference { Stop(__func__); }
- (void)setUserVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)value { Stop(__func__); }
- (LAContext *)authenticatedContext { Stop(__func__); }
- (void)setAuthenticatedContext:(LAContext *)value { Stop(__func__); }
- (ASPublicKeyCredentialClientData *)clientData { Stop(__func__); }
- (BOOL)shouldShowHybridTransport { Stop(__func__); }
- (void)setShouldShowHybridTransport:(BOOL)value { Stop(__func__); }
@end

@implementation ASAuthorizationPlatformPublicKeyCredentialDescriptor
- (nonnull instancetype)initWithCredentialID:(nonnull NSData *)credentialID { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (void)setCredentialID:(NSData *)value { Stop(__func__); }
@end

@implementation ASAuthorizationPlatformPublicKeyCredentialProvider
- (nonnull instancetype)initWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier { Stop(__func__); }
- (nonnull ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithChallenge:(nonnull NSData *)challenge name:(nonnull NSString *)name userID:(nonnull NSData *)userID { Stop(__func__); }
- (nonnull ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithChallenge:(nonnull NSData *)challenge name:(nonnull NSString *)name userID:(nonnull NSData *)userID requestStyle:(ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle)requestStyle { Stop(__func__); }
- (nonnull ASAuthorizationPlatformPublicKeyCredentialAssertionRequest *)createCredentialAssertionRequestWithChallenge:(nonnull NSData *)challenge { Stop(__func__); }
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (nonnull ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData name:(nonnull NSString *)name userID:(nonnull NSData *)userID { Stop(__func__); }
- (nonnull ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData name:(nonnull NSString *)name userID:(nonnull NSData *)userID requestStyle:(ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle)requestStyle { Stop(__func__); }
- (nonnull ASAuthorizationPlatformPublicKeyCredentialAssertionRequest *)createCredentialAssertionRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData { Stop(__func__); }
@end

@implementation ASAuthorizationPlatformPublicKeyCredentialRegistration
- (ASAuthorizationPublicKeyCredentialAttachment)attachment { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialLargeBlobRegistrationOutput *)largeBlob { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFRegistrationOutput *)prf { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSData *)rawClientDataJSON { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (NSData *)rawAttestationObject { Stop(__func__); }
@end

@implementation ASAuthorizationPlatformPublicKeyCredentialRegistrationRequest
- (ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput *)largeBlob { Stop(__func__); }
- (void)setLargeBlob:(ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFRegistrationInput *)prf { Stop(__func__); }
- (void)setPrf:(ASAuthorizationPublicKeyCredentialPRFRegistrationInput *)value { Stop(__func__); }
- (ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle)requestStyle { Stop(__func__); }
- (void)setRequestStyle:(ASAuthorizationPlatformPublicKeyCredentialRegistrationRequestStyle)value { Stop(__func__); }
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (NSData *)userID { Stop(__func__); }
- (void)setUserID:(NSData *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (void)setDisplayName:(NSString *)value { Stop(__func__); }
- (NSData *)challenge { Stop(__func__); }
- (void)setChallenge:(NSData *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference { Stop(__func__); }
- (void)setUserVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialAttestationKind)attestationPreference { Stop(__func__); }
- (void)setAttestationPreference:(ASAuthorizationPublicKeyCredentialAttestationKind)value { Stop(__func__); }
- (ASPublicKeyCredentialClientData *)clientData { Stop(__func__); }
- (NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> *)excludedCredentials { Stop(__func__); }
- (void)setExcludedCredentials:(NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> *)value { Stop(__func__); }
- (BOOL)shouldShowHybridTransport { Stop(__func__); }
- (void)setShouldShowHybridTransport:(BOOL)value { Stop(__func__); }
@end

@implementation ASAuthorizationProviderExtensionAuthorizationRequest
- (void)doNotHandle { Stop(__func__); }
- (void)cancel { Stop(__func__); }
- (void)complete { Stop(__func__); }
- (void)completeWithHTTPAuthorizationHeaders:(nonnull NSDictionary<NSString *,NSString *> *)httpAuthorizationHeaders { Stop(__func__); }
- (void)completeWithHTTPResponse:(nonnull NSHTTPURLResponse *)httpResponse httpBody:(nullable NSData *)httpBody { Stop(__func__); }
- (void)completeWithAuthorizationResult:(nonnull ASAuthorizationProviderExtensionAuthorizationResult *)authorizationResult { Stop(__func__); }
- (void)completeWithError:(nonnull NSError *)error { Stop(__func__); }
- (void)presentAuthorizationViewControllerWithCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (ASAuthorizationProviderAuthorizationOperation)requestedOperation { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)httpHeaders { Stop(__func__); }
- (NSData *)httpBody { Stop(__func__); }
- (NSString *)realm { Stop(__func__); }
- (NSDictionary *)extensionData { Stop(__func__); }
- (NSString *)callerBundleIdentifier { Stop(__func__); }
- (NSDictionary *)authorizationOptions { Stop(__func__); }
- (BOOL)isCallerManaged { Stop(__func__); }
- (NSString *)callerTeamIdentifier { Stop(__func__); }
- (NSString *)localizedCallerDisplayName { Stop(__func__); }
- (NSData *)callerAuditToken { Stop(__func__); }
- (BOOL)isUserInterfaceEnabled { Stop(__func__); }
- (ASAuthorizationProviderExtensionLoginManager *)loginManager { Stop(__func__); }
@end

@implementation ASAuthorizationProviderExtensionAuthorizationResult
- (nonnull instancetype)initWithHTTPAuthorizationHeaders:(nonnull NSDictionary<NSString *,NSString *> *)httpAuthorizationHeaders { Stop(__func__); }
- (nonnull instancetype)initWithHTTPResponse:(nonnull NSHTTPURLResponse *)httpResponse httpBody:(nullable NSData *)httpBody { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)httpAuthorizationHeaders { Stop(__func__); }
- (void)setHttpAuthorizationHeaders:(NSDictionary<NSString *,NSString *> *)value { Stop(__func__); }
- (NSHTTPURLResponse *)httpResponse { Stop(__func__); }
- (void)setHttpResponse:(NSHTTPURLResponse *)value { Stop(__func__); }
- (NSData *)httpBody { Stop(__func__); }
- (void)setHttpBody:(NSData *)value { Stop(__func__); }
- (NSArray *)privateKeys { Stop(__func__); }
- (void)setPrivateKeys:(NSArray *)value { Stop(__func__); }
@end

@implementation ASAuthorizationProviderExtensionKerberosMapping
- (NSString *)ticketKeyPath { Stop(__func__); }
- (void)setTicketKeyPath:(NSString *)value { Stop(__func__); }
- (NSString *)messageBufferKeyName { Stop(__func__); }
- (void)setMessageBufferKeyName:(NSString *)value { Stop(__func__); }
- (NSString *)realmKeyName { Stop(__func__); }
- (void)setRealmKeyName:(NSString *)value { Stop(__func__); }
- (NSString *)serviceNameKeyName { Stop(__func__); }
- (void)setServiceNameKeyName:(NSString *)value { Stop(__func__); }
- (NSString *)clientNameKeyName { Stop(__func__); }
- (void)setClientNameKeyName:(NSString *)value { Stop(__func__); }
- (NSString *)encryptionKeyTypeKeyName { Stop(__func__); }
- (void)setEncryptionKeyTypeKeyName:(NSString *)value { Stop(__func__); }
- (NSString *)sessionKeyKeyName { Stop(__func__); }
- (void)setSessionKeyKeyName:(NSString *)value { Stop(__func__); }
@end

@implementation ASAuthorizationProviderExtensionLoginConfiguration
- (nonnull instancetype)initWithClientID:(nonnull NSString *)clientID issuer:(nonnull NSString *)issuer tokenEndpointURL:(nonnull NSURL *)tokenEndpointURL jwksEndpointURL:(nonnull NSURL *)jwksEndpointURL audience:(nullable NSString *)audience { Stop(__func__); }
+ (void)configurationWithOpenIDConfigurationURL:(nonnull NSURL *)openIDConfigurationURL clientID:(nonnull NSString *)clientID issuer:(nullable NSString *)issuer completion:(nonnull void (^)(ASAuthorizationProviderExtensionLoginConfiguration * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (NSString *)invalidCredentialPredicate { Stop(__func__); }
- (void)setInvalidCredentialPredicate:(NSString *)value { Stop(__func__); }
- (NSString *)accountDisplayName { Stop(__func__); }
- (void)setAccountDisplayName:(NSString *)value { Stop(__func__); }
- (NSString *)clientID { Stop(__func__); }
- (NSString *)issuer { Stop(__func__); }
- (NSString *)audience { Stop(__func__); }
- (void)setAudience:(NSString *)value { Stop(__func__); }
- (NSURL *)tokenEndpointURL { Stop(__func__); }
- (void)setTokenEndpointURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)jwksEndpointURL { Stop(__func__); }
- (void)setJwksEndpointURL:(NSURL *)value { Stop(__func__); }
- (NSArray *)jwksTrustedRootCertificates { Stop(__func__); }
- (void)setJwksTrustedRootCertificates:(NSArray *)value { Stop(__func__); }
- (NSData *)deviceContext { Stop(__func__); }
- (void)setDeviceContext:(NSData *)value { Stop(__func__); }
- (ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicy)userSecureEnclaveKeyBiometricPolicy { Stop(__func__); }
- (void)setUserSecureEnclaveKeyBiometricPolicy:(ASAuthorizationProviderExtensionUserSecureEnclaveKeyBiometricPolicy)value { Stop(__func__); }
- (NSURL *)nonceEndpointURL { Stop(__func__); }
- (void)setNonceEndpointURL:(NSURL *)value { Stop(__func__); }
- (NSString *)nonceResponseKeypath { Stop(__func__); }
- (void)setNonceResponseKeypath:(NSString *)value { Stop(__func__); }
- (NSString *)serverNonceClaimName { Stop(__func__); }
- (void)setServerNonceClaimName:(NSString *)value { Stop(__func__); }
- (NSArray<NSURLQueryItem *> *)customNonceRequestValues { Stop(__func__); }
- (void)setCustomNonceRequestValues:(NSArray<NSURLQueryItem *> *)value { Stop(__func__); }
- (NSNumber *)serverNonceExpirationTime { Stop(__func__); }
- (void)setServerNonceExpirationTime:(NSNumber *)value { Stop(__func__); }
- (BOOL)setCustomAssertionRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setCustomAssertionRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSString *)additionalScopes { Stop(__func__); }
- (void)setAdditionalScopes:(NSString *)value { Stop(__func__); }
- (NSString *)additionalAuthorizationScopes { Stop(__func__); }
- (void)setAdditionalAuthorizationScopes:(NSString *)value { Stop(__func__); }
- (BOOL)includePlatformSSOAuthorizationScopes { Stop(__func__); }
- (void)setIncludePlatformSSOAuthorizationScopes:(BOOL)value { Stop(__func__); }
- (BOOL)includePreviousRefreshTokenInLoginRequest { Stop(__func__); }
- (void)setIncludePreviousRefreshTokenInLoginRequest:(BOOL)value { Stop(__func__); }
- (NSString *)previousRefreshTokenClaimName { Stop(__func__); }
- (void)setPreviousRefreshTokenClaimName:(NSString *)value { Stop(__func__); }
- (NSString *)customRequestJWTParameterName { Stop(__func__); }
- (void)setCustomRequestJWTParameterName:(NSString *)value { Stop(__func__); }
- (NSArray<NSURLQueryItem *> *)customLoginRequestValues { Stop(__func__); }
- (void)setCustomLoginRequestValues:(NSArray<NSURLQueryItem *> *)value { Stop(__func__); }
- (BOOL)setCustomLoginRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setCustomLoginRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSString *)uniqueIdentifierClaimName { Stop(__func__); }
- (void)setUniqueIdentifierClaimName:(NSString *)value { Stop(__func__); }
- (NSString *)groupRequestClaimName { Stop(__func__); }
- (void)setGroupRequestClaimName:(NSString *)value { Stop(__func__); }
- (NSString *)groupResponseClaimName { Stop(__func__); }
- (void)setGroupResponseClaimName:(NSString *)value { Stop(__func__); }
- (NSArray<ASAuthorizationProviderExtensionKerberosMapping *> *)kerberosTicketMappings { Stop(__func__); }
- (void)setKerberosTicketMappings:(NSArray<ASAuthorizationProviderExtensionKerberosMapping *> *)value { Stop(__func__); }
- (NSURL *)refreshEndpointURL { Stop(__func__); }
- (void)setRefreshEndpointURL:(NSURL *)value { Stop(__func__); }
- (NSArray<NSURLQueryItem *> *)customRefreshRequestValues { Stop(__func__); }
- (void)setCustomRefreshRequestValues:(NSArray<NSURLQueryItem *> *)value { Stop(__func__); }
- (BOOL)setCustomRefreshRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setCustomRefreshRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (ASAuthorizationProviderExtensionFederationType)federationType { Stop(__func__); }
- (void)setFederationType:(ASAuthorizationProviderExtensionFederationType)value { Stop(__func__); }
- (ASAuthorizationProviderExtensionFederationType)fallbackFederationType { Stop(__func__); }
- (void)setFallbackFederationType:(ASAuthorizationProviderExtensionFederationType)value { Stop(__func__); }
- (NSString *)federationRequestURN { Stop(__func__); }
- (void)setFederationRequestURN:(NSString *)value { Stop(__func__); }
- (NSURL *)federationMEXURL { Stop(__func__); }
- (void)setFederationMEXURL:(NSURL *)value { Stop(__func__); }
- (NSURL *)federationUserPreauthenticationURL { Stop(__func__); }
- (void)setFederationUserPreauthenticationURL:(NSURL *)value { Stop(__func__); }
- (NSString *)federationMEXURLKeypath { Stop(__func__); }
- (void)setFederationMEXURLKeypath:(NSString *)value { Stop(__func__); }
- (NSString *)federationPredicate { Stop(__func__); }
- (void)setFederationPredicate:(NSString *)value { Stop(__func__); }
- (NSArray<NSURLQueryItem *> *)customFederationUserPreauthenticationRequestValues { Stop(__func__); }
- (void)setCustomFederationUserPreauthenticationRequestValues:(NSArray<NSURLQueryItem *> *)value { Stop(__func__); }
- (NSURL *)authorizationURL { Stop(__func__); }
- (void)setAuthorizationURL:(NSURL *)value { Stop(__func__); }
- (NSString *)authorizationURLKeypath { Stop(__func__); }
- (void)setAuthorizationURLKeypath:(NSString *)value { Stop(__func__); }
- (SecKeyRef)loginRequestEncryptionPublicKey { Stop(__func__); }
- (void)setLoginRequestEncryptionPublicKey:(SecKeyRef)value { Stop(__func__); }
- (NSData *)loginRequestEncryptionAPVPrefix { Stop(__func__); }
- (void)setLoginRequestEncryptionAPVPrefix:(NSData *)value { Stop(__func__); }
- (ASAuthorizationProviderExtensionEncryptionAlgorithm)loginRequestEncryptionAlgorithm { Stop(__func__); }
- (void)setLoginRequestEncryptionAlgorithm:(ASAuthorizationProviderExtensionEncryptionAlgorithm)value { Stop(__func__); }
- (NSData *)loginRequestHPKEPreSharedKey { Stop(__func__); }
- (void)setLoginRequestHPKEPreSharedKey:(NSData *)value { Stop(__func__); }
- (NSData *)loginRequestHPKEPreSharedKeyID { Stop(__func__); }
- (void)setLoginRequestHPKEPreSharedKeyID:(NSData *)value { Stop(__func__); }
- (NSURL *)keyEndpointURL { Stop(__func__); }
- (void)setKeyEndpointURL:(NSURL *)value { Stop(__func__); }
- (NSArray<NSURLQueryItem *> *)customKeyExchangeRequestValues { Stop(__func__); }
- (void)setCustomKeyExchangeRequestValues:(NSArray<NSURLQueryItem *> *)value { Stop(__func__); }
- (BOOL)setCustomKeyExchangeRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setCustomKeyExchangeRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSArray<NSURLQueryItem *> *)customKeyRequestValues { Stop(__func__); }
- (void)setCustomKeyRequestValues:(NSArray<NSURLQueryItem *> *)value { Stop(__func__); }
- (BOOL)setCustomKeyRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setCustomKeyRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSData *)hpkePreSharedKey { Stop(__func__); }
- (void)setHpkePreSharedKey:(NSData *)value { Stop(__func__); }
- (NSData *)hpkePreSharedKeyID { Stop(__func__); }
- (void)setHpkePreSharedKeyID:(NSData *)value { Stop(__func__); }
- (SecKeyRef)hpkeAuthPublicKey { Stop(__func__); }
- (void)setHpkeAuthPublicKey:(SecKeyRef)value { Stop(__func__); }
@end

@implementation ASAuthorizationProviderExtensionLoginManager
- (BOOL)isDeviceRegistered { Stop(__func__); }
- (BOOL)isUserRegistered { Stop(__func__); }
- (NSString *)registrationToken { Stop(__func__); }
- (ASAuthorizationProviderExtensionAuthenticationMethod)authenticationMethod { Stop(__func__); }
- (NSDictionary *)extensionData { Stop(__func__); }
- (NSString *)loginUserName { Stop(__func__); }
- (void)setLoginUserName:(NSString *)value { Stop(__func__); }
- (ASAuthorizationProviderExtensionUserLoginConfiguration *)userLoginConfiguration { Stop(__func__); }
- (BOOL)saveUserLoginConfiguration:(nonnull ASAuthorizationProviderExtensionUserLoginConfiguration *)userLoginConfiguration error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (NSDictionary *)ssoTokens { Stop(__func__); }
- (void)setSsoTokens:(NSDictionary *)value { Stop(__func__); }
- (ASAuthorizationProviderExtensionLoginConfiguration *)loginConfiguration { Stop(__func__); }
- (BOOL)saveLoginConfiguration:(nonnull ASAuthorizationProviderExtensionLoginConfiguration *)loginConfiguration error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (void)saveCertificate:(nonnull SecCertificateRef)certificate keyType:(ASAuthorizationProviderExtensionKeyType)keyType { Stop(__func__); }
- (nullable SecKeyRef)copyKeyForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType { Stop(__func__); }
- (nullable SecIdentityRef)copyIdentityForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType { Stop(__func__); }
- (nullable SecKeyRef)beginKeyRotationForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType { Stop(__func__); }
- (void)completeKeyRotationForKeyType:(ASAuthorizationProviderExtensionKeyType)keyType { Stop(__func__); }
- (void)userNeedsReauthenticationWithCompletion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (void)deviceRegistrationsNeedsRepair { Stop(__func__); }
- (void)userRegistrationsNeedsRepair { Stop(__func__); }
- (void)decryptionKeysNeedRepair { Stop(__func__); }
- (void)resetKeys { Stop(__func__); }
- (void)resetDeviceKeys { Stop(__func__); }
- (void)resetUserSecureEnclaveKey { Stop(__func__); }
- (void)attestKey:(ASAuthorizationProviderExtensionKeyType)keyType clientDataHash:(nonnull NSData *)clientDataHash completion:(nonnull void (^)(NSArray * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)attestPendingKey:(ASAuthorizationProviderExtensionKeyType)keyType clientDataHash:(nonnull NSData *)clientDataHash completion:(nonnull void (^)(NSArray * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)presentRegistrationViewControllerWithCompletion:(nonnull void (^)(NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation ASAuthorizationProviderExtensionUserLoginConfiguration
- (NSString *)loginUserName { Stop(__func__); }
- (void)setLoginUserName:(NSString *)value { Stop(__func__); }
- (nonnull instancetype)initWithLoginUserName:(nonnull NSString *)loginUserName { Stop(__func__); }
- (BOOL)setCustomAssertionRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setCustomAssertionRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setCustomLoginRequestHeaderClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (BOOL)setCustomLoginRequestBodyClaims:(nonnull NSDictionary<NSString *,id> *)claims returningError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialLargeBlobAssertionInput
- (nonnull instancetype)initWithOperation:(ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperation)operation { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialLargeBlobAssertionOperation)operation { Stop(__func__); }
- (NSData *)dataToWrite { Stop(__func__); }
- (void)setDataToWrite:(NSData *)value { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput
- (NSData *)readData { Stop(__func__); }
- (BOOL)didWrite { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput
- (nonnull instancetype)initWithSupportRequirement:(ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement)requirement { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement)supportRequirement { Stop(__func__); }
- (void)setSupportRequirement:(ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement)value { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialLargeBlobRegistrationOutput
- (BOOL)isSupported { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialPRFAssertionInput
- (nonnull instancetype)initWithInputValues:(nullable ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *)inputValues perCredentialInputValues:(nullable NSDictionary<NSData *,ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *> *)perCredentialInputValues { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *)inputValues { Stop(__func__); }
- (NSDictionary<NSData *,ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *> *)perCredentialInputValues { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialPRFAssertionInputValues
- (nonnull instancetype)initWithSaltInput1:(nonnull NSData *)saltInput1 saltInput2:(nullable NSData *)saltInput2 { Stop(__func__); }
- (NSData *)saltInput1 { Stop(__func__); }
- (NSData *)saltInput2 { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialPRFAssertionOutput
- (NSData *)first { Stop(__func__); }
- (NSData *)second { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialPRFRegistrationInput
+ (nonnull instancetype)checkForSupport { Stop(__func__); }
- (nonnull instancetype)initWithInputValues:(nullable ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *)inputValues { Stop(__func__); }
- (BOOL)shouldCheckForSupport { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFAssertionInputValues *)inputValues { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialPRFRegistrationOutput
- (BOOL)isSupported { Stop(__func__); }
- (NSData *)first { Stop(__func__); }
- (NSData *)second { Stop(__func__); }
@end

@implementation ASAuthorizationPublicKeyCredentialParameters
- (nonnull instancetype)initWithAlgorithm:(ASCOSEAlgorithmIdentifier)algorithm { Stop(__func__); }
- (ASCOSEAlgorithmIdentifier)algorithm { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation ASAuthorizationRequest
- (id<ASAuthorizationProvider>)provider { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASAuthorizationSecurityKeyPublicKeyCredentialAssertion
- (BOOL)appID { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFAssertionOutput *)prf { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSData *)rawClientDataJSON { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (NSData *)rawAuthenticatorData { Stop(__func__); }
- (NSData *)userID { Stop(__func__); }
- (NSData *)signature { Stop(__func__); }
@end

@implementation ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest
- (NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor *> *)allowedCredentials { Stop(__func__); }
- (void)setAllowedCredentials:(NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor *> *)value { Stop(__func__); }
- (NSString *)appID { Stop(__func__); }
- (void)setAppID:(NSString *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFAssertionInput *)prf { Stop(__func__); }
- (void)setPrf:(ASAuthorizationPublicKeyCredentialPRFAssertionInput *)value { Stop(__func__); }
- (NSData *)challenge { Stop(__func__); }
- (void)setChallenge:(NSData *)value { Stop(__func__); }
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (void)setRelyingPartyIdentifier:(NSString *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference { Stop(__func__); }
- (void)setUserVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)value { Stop(__func__); }
- (ASPublicKeyCredentialClientData *)clientData { Stop(__func__); }
@end

@implementation ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor
- (nonnull instancetype)initWithCredentialID:(nonnull NSData *)credentialID transports:(nonnull NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> *)allowedTransports { Stop(__func__); }
- (NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> *)transports { Stop(__func__); }
- (void)setTransports:(NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> *)value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (void)setCredentialID:(NSData *)value { Stop(__func__); }
@end

@implementation ASAuthorizationSecurityKeyPublicKeyCredentialProvider
- (nonnull instancetype)initWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier { Stop(__func__); }
- (nonnull ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithChallenge:(nonnull NSData *)challenge displayName:(nonnull NSString *)displayName name:(nonnull NSString *)name userID:(nonnull NSData *)userID { Stop(__func__); }
- (nonnull ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest *)createCredentialAssertionRequestWithChallenge:(nonnull NSData *)challenge { Stop(__func__); }
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (nonnull ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest *)createCredentialRegistrationRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData displayName:(nonnull NSString *)displayName name:(nonnull NSString *)name userID:(nonnull NSData *)userID { Stop(__func__); }
- (nonnull ASAuthorizationSecurityKeyPublicKeyCredentialAssertionRequest *)createCredentialAssertionRequestWithClientData:(nonnull ASPublicKeyCredentialClientData *)clientData { Stop(__func__); }
@end

@implementation ASAuthorizationSecurityKeyPublicKeyCredentialRegistration
- (NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> *)transports { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFRegistrationOutput *)prf { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (NSData *)rawClientDataJSON { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (NSData *)rawAttestationObject { Stop(__func__); }
@end

@implementation ASAuthorizationSecurityKeyPublicKeyCredentialRegistrationRequest
- (NSArray<ASAuthorizationPublicKeyCredentialParameters *> *)credentialParameters { Stop(__func__); }
- (void)setCredentialParameters:(NSArray<ASAuthorizationPublicKeyCredentialParameters *> *)value { Stop(__func__); }
- (NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor *> *)excludedCredentials { Stop(__func__); }
- (void)setExcludedCredentials:(NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor *> *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialResidentKeyPreference)residentKeyPreference { Stop(__func__); }
- (void)setResidentKeyPreference:(ASAuthorizationPublicKeyCredentialResidentKeyPreference)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialPRFRegistrationInput *)prf { Stop(__func__); }
- (void)setPrf:(ASAuthorizationPublicKeyCredentialPRFRegistrationInput *)value { Stop(__func__); }
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (NSData *)userID { Stop(__func__); }
- (void)setUserID:(NSData *)value { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (void)setName:(NSString *)value { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (void)setDisplayName:(NSString *)value { Stop(__func__); }
- (NSData *)challenge { Stop(__func__); }
- (void)setChallenge:(NSData *)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference { Stop(__func__); }
- (void)setUserVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)value { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialAttestationKind)attestationPreference { Stop(__func__); }
- (void)setAttestationPreference:(ASAuthorizationPublicKeyCredentialAttestationKind)value { Stop(__func__); }
- (ASPublicKeyCredentialClientData *)clientData { Stop(__func__); }
@end

@implementation ASAuthorizationSingleSignOnCredential
- (NSString *)state { Stop(__func__); }
- (NSData *)accessToken { Stop(__func__); }
- (NSData *)identityToken { Stop(__func__); }
- (NSArray<ASAuthorizationScope> *)authorizedScopes { Stop(__func__); }
- (NSHTTPURLResponse *)authenticatedResponse { Stop(__func__); }
- (NSArray *)privateKeys { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASAuthorizationSingleSignOnProvider
+ (nonnull instancetype)authorizationProviderWithIdentityProviderURL:(nonnull NSURL *)url { Stop(__func__); }
- (nonnull ASAuthorizationSingleSignOnRequest *)createRequest { Stop(__func__); }
- (NSURL *)url { Stop(__func__); }
- (BOOL)canPerformAuthorization { Stop(__func__); }
@end

@implementation ASAuthorizationSingleSignOnRequest
- (NSArray<NSURLQueryItem *> *)authorizationOptions { Stop(__func__); }
- (void)setAuthorizationOptions:(NSArray<NSURLQueryItem *> *)value { Stop(__func__); }
- (BOOL)isUserInterfaceEnabled { Stop(__func__); }
- (void)setUserInterfaceEnabled:(BOOL)value { Stop(__func__); }
@end

@implementation ASAuthorizationWebBrowserPlatformPublicKeyCredential
- (NSString *)name { Stop(__func__); }
- (NSString *)customTitle { Stop(__func__); }
- (NSString *)relyingParty { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (NSData *)userHandle { Stop(__func__); }
- (NSString *)providerName { Stop(__func__); }
@end

@implementation ASAuthorizationWebBrowserPublicKeyCredentialManager
+ (BOOL)isDeviceConfiguredForPasskeys { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (void)requestAuthorizationForPublicKeyCredentials:(nonnull void (^)(ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationState))completionHandler { Stop(__func__); }
- (void)platformCredentialsForRelyingParty:(nonnull NSString *)relyingParty completionHandler:(nonnull void (^)(NSArray<ASAuthorizationWebBrowserPlatformPublicKeyCredential *> * _Nonnull))completionHandler { Stop(__func__); }
- (ASAuthorizationWebBrowserPublicKeyCredentialManagerAuthorizationState)authorizationStateForPlatformCredentials { Stop(__func__); }
@end

@implementation ASCredentialIdentityStore
+ (ASCredentialIdentityStore *)sharedStore { Stop(__func__); }
- (void)getCredentialIdentityStoreStateWithCompletion:(nonnull void (^)(ASCredentialIdentityStoreState * _Nonnull))completion { Stop(__func__); }
- (void)getCredentialIdentitiesForService:(nullable ASCredentialServiceIdentifier *)serviceIdentifier credentialIdentityTypes:(ASCredentialIdentityTypes)credentialIdentityTypes completionHandler:(nonnull void (^)(NSArray<id<ASCredentialIdentity>> * _Nonnull))completionHandler { Stop(__func__); }
- (void)saveCredentialIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)saveCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)removeCredentialIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)removeCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)credentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)removeAllCredentialIdentitiesWithCompletion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)replaceCredentialIdentitiesWithIdentities:(nonnull NSArray<ASPasswordCredentialIdentity *> *)newCredentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
- (void)replaceCredentialIdentityEntries:(nonnull NSArray<id<ASCredentialIdentity>> *)newCredentialIdentities completion:(void (^ _Nullable)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation ASCredentialIdentityStoreState
- (BOOL)isEnabled { Stop(__func__); }
- (BOOL)supportsIncrementalUpdates { Stop(__func__); }
@end

@implementation ASCredentialProviderExtensionContext
- (void)completeRequestWithSelectedCredential:(nonnull ASPasswordCredential *)credential completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (void)completeAssertionRequestWithSelectedPasskeyCredential:(nonnull ASPasskeyAssertionCredential *)credential completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (void)completeRegistrationRequestWithSelectedPasskeyCredential:(nonnull ASPasskeyRegistrationCredential *)credential completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (void)completeOneTimeCodeRequestWithSelectedCredential:(nonnull ASOneTimeCodeCredential *)credential completionHandler:(void (^ _Nullable)(BOOL))completionHandler { Stop(__func__); }
- (void)completeExtensionConfigurationRequest { Stop(__func__); }
- (void)cancelRequestWithError:(nonnull NSError *)error { Stop(__func__); }
@end

@implementation ASCredentialProviderViewController
- (ASCredentialProviderExtensionContext *)extensionContext { Stop(__func__); }
- (void)prepareCredentialListForServiceIdentifiers:(nonnull NSArray<ASCredentialServiceIdentifier *> *)serviceIdentifiers { Stop(__func__); }
- (void)prepareCredentialListForServiceIdentifiers:(nonnull NSArray<ASCredentialServiceIdentifier *> *)serviceIdentifiers requestParameters:(nonnull ASPasskeyCredentialRequestParameters *)requestParameters { Stop(__func__); }
- (void)prepareOneTimeCodeCredentialListForServiceIdentifiers:(nonnull NSArray<ASCredentialServiceIdentifier *> *)serviceIdentifiers { Stop(__func__); }
- (void)provideCredentialWithoutUserInteractionForIdentity:(nonnull ASPasswordCredentialIdentity *)credentialIdentity { Stop(__func__); }
- (void)provideCredentialWithoutUserInteractionForRequest:(nonnull id<ASCredentialRequest>)credentialRequest { Stop(__func__); }
- (void)prepareInterfaceToProvideCredentialForIdentity:(nonnull ASPasswordCredentialIdentity *)credentialIdentity { Stop(__func__); }
- (void)prepareInterfaceToProvideCredentialForRequest:(nonnull id<ASCredentialRequest>)credentialRequest { Stop(__func__); }
- (void)prepareInterfaceForExtensionConfiguration { Stop(__func__); }
- (void)prepareInterfaceForPasskeyRegistration:(nonnull id<ASCredentialRequest>)registrationRequest { Stop(__func__); }
- (void)performPasskeyRegistrationWithoutUserInteractionIfPossible:(nonnull ASPasskeyCredentialRequest *)registrationRequest { Stop(__func__); }
- (void)reportPublicKeyCredentialUpdateForRelyingParty:(nonnull NSString *)relyingParty userHandle:(nonnull NSData *)userHandle newName:(nonnull NSString *)newName { Stop(__func__); }
- (void)reportUnknownPublicKeyCredentialForRelyingParty:(nonnull NSString *)relyingParty credentialID:(nonnull NSData *)credentialID { Stop(__func__); }
- (void)reportAllAcceptedPublicKeyCredentialsForRelyingParty:(nonnull NSString *)relyingParty userHandle:(nonnull NSData *)userHandle acceptedCredentialIDs:(nonnull NSArray<NSData *> *)acceptedCredentialIDs { Stop(__func__); }
- (void)reportUnusedPasswordCredentialForDomain:(nonnull NSString *)domain userName:(nonnull NSString *)userName { Stop(__func__); }
@end

@implementation ASCredentialServiceIdentifier
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier type:(ASCredentialServiceIdentifierType)type { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier type:(ASCredentialServiceIdentifierType)type displayName:(nonnull NSString *)displayName { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (ASCredentialServiceIdentifierType)type { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASOneTimeCodeCredential
+ (nonnull instancetype)credentialWithCode:(nonnull NSString *)code { Stop(__func__); }
- (nonnull instancetype)initWithCode:(nonnull NSString *)code { Stop(__func__); }
- (NSString *)code { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASOneTimeCodeCredentialIdentity
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier label:(nonnull NSString *)label recordIdentifier:(nullable NSString *)recordIdentifier { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (ASCredentialServiceIdentifier *)serviceIdentifier { Stop(__func__); }
- (NSString *)user { Stop(__func__); }
- (NSString *)recordIdentifier { Stop(__func__); }
- (NSInteger)rank { Stop(__func__); }
- (void)setRank:(NSInteger)value { Stop(__func__); }
@end

@implementation ASOneTimeCodeCredentialRequest
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASOneTimeCodeCredentialIdentity *)credentialIdentity { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (ASCredentialRequestType)type { Stop(__func__); }
- (id<ASCredentialIdentity>)credentialIdentity { Stop(__func__); }
@end

@implementation ASPasskeyAssertionCredential
- (nonnull instancetype)initWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID { Stop(__func__); }
- (nonnull instancetype)initWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID extensionOutput:(nullable ASPasskeyAssertionCredentialExtensionOutput *)extensionOutput { Stop(__func__); }
+ (nonnull instancetype)credentialWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID { Stop(__func__); }
- (NSData *)userHandle { Stop(__func__); }
- (NSString *)relyingParty { Stop(__func__); }
- (NSData *)signature { Stop(__func__); }
- (NSData *)clientDataHash { Stop(__func__); }
- (NSData *)authenticatorData { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (ASPasskeyAssertionCredentialExtensionOutput *)extensionOutput { Stop(__func__); }
- (void)setExtensionOutput:(ASPasskeyAssertionCredentialExtensionOutput *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASPasskeyAssertionCredentialExtensionInput
- (ASAuthorizationPublicKeyCredentialLargeBlobAssertionInput *)largeBlob { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASPasskeyAssertionCredentialExtensionOutput
- (nonnull instancetype)initWithLargeBlobOutput:(nullable ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput *)largeBlob { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput *)largeBlobAssertionOutput { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASPasskeyCredentialIdentity
- (nonnull instancetype)initWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier userName:(nonnull NSString *)userName credentialID:(nonnull NSData *)credentialID userHandle:(nonnull NSData *)userHandle recordIdentifier:(nullable NSString *)recordIdentifier { Stop(__func__); }
+ (nonnull instancetype)identityWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier userName:(nonnull NSString *)userName credentialID:(nonnull NSData *)credentialID userHandle:(nonnull NSData *)userHandle recordIdentifier:(nullable NSString *)recordIdentifier { Stop(__func__); }
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (NSString *)userName { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (NSData *)userHandle { Stop(__func__); }
- (NSString *)recordIdentifier { Stop(__func__); }
- (NSInteger)rank { Stop(__func__); }
- (void)setRank:(NSInteger)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (ASCredentialServiceIdentifier *)serviceIdentifier { Stop(__func__); }
- (NSString *)user { Stop(__func__); }
@end

@implementation ASPasskeyCredentialRequest
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms { Stop(__func__); }
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms assertionExtensionInput:(nullable ASPasskeyAssertionCredentialExtensionInput *)assertionExtensionInput { Stop(__func__); }
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms registrationExtensionInput:(nullable ASPasskeyRegistrationCredentialExtensionInput *)registrationExtensionInput { Stop(__func__); }
+ (nonnull instancetype)requestWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms { Stop(__func__); }
- (NSData *)clientDataHash { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference { Stop(__func__); }
- (void)setUserVerificationPreference:(ASAuthorizationPublicKeyCredentialUserVerificationPreference)value { Stop(__func__); }
- (NSArray<NSNumber *> *)supportedAlgorithms { Stop(__func__); }
- (NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> *)excludedCredentials { Stop(__func__); }
- (ASPasskeyAssertionCredentialExtensionInput *)assertionExtensionInput { Stop(__func__); }
- (ASPasskeyRegistrationCredentialExtensionInput *)registrationExtensionInput { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (ASCredentialRequestType)type { Stop(__func__); }
- (id<ASCredentialIdentity>)credentialIdentity { Stop(__func__); }
@end

@implementation ASPasskeyCredentialRequestParameters
- (NSString *)relyingPartyIdentifier { Stop(__func__); }
- (NSData *)clientDataHash { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference { Stop(__func__); }
- (NSArray<NSData *> *)allowedCredentials { Stop(__func__); }
- (ASPasskeyAssertionCredentialExtensionInput *)extensionInput { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation ASPasskeyRegistrationCredential
- (nonnull instancetype)initWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject { Stop(__func__); }
- (nonnull instancetype)initWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject extensionOutput:(nullable ASPasskeyRegistrationCredentialExtensionOutput *)extensionOutput { Stop(__func__); }
+ (nonnull instancetype)credentialWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject { Stop(__func__); }
- (NSString *)relyingParty { Stop(__func__); }
- (NSData *)clientDataHash { Stop(__func__); }
- (NSData *)credentialID { Stop(__func__); }
- (NSData *)attestationObject { Stop(__func__); }
- (ASPasskeyRegistrationCredentialExtensionOutput *)extensionOutput { Stop(__func__); }
- (void)setExtensionOutput:(ASPasskeyRegistrationCredentialExtensionOutput *)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASPasskeyRegistrationCredentialExtensionInput
- (ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput *)largeBlob { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASPasskeyRegistrationCredentialExtensionOutput
- (nonnull instancetype)initWithLargeBlobOutput:(nullable ASAuthorizationPublicKeyCredentialLargeBlobRegistrationOutput *)largeBlob { Stop(__func__); }
- (ASAuthorizationPublicKeyCredentialLargeBlobRegistrationOutput *)largeBlobRegistrationOutput { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASPasswordCredential
- (nonnull instancetype)initWithUser:(nonnull NSString *)user password:(nonnull NSString *)password { Stop(__func__); }
+ (nonnull instancetype)credentialWithUser:(nonnull NSString *)user password:(nonnull NSString *)password { Stop(__func__); }
- (NSString *)user { Stop(__func__); }
- (NSString *)password { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASPasswordCredentialIdentity
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier user:(nonnull NSString *)user recordIdentifier:(nullable NSString *)recordIdentifier { Stop(__func__); }
+ (nonnull instancetype)identityWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier user:(nonnull NSString *)user recordIdentifier:(nullable NSString *)recordIdentifier { Stop(__func__); }
- (ASCredentialServiceIdentifier *)serviceIdentifier { Stop(__func__); }
- (NSString *)user { Stop(__func__); }
- (NSString *)recordIdentifier { Stop(__func__); }
- (NSInteger)rank { Stop(__func__); }
- (void)setRank:(NSInteger)value { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation ASPasswordCredentialRequest
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasswordCredentialIdentity *)credentialIdentity { Stop(__func__); }
+ (nonnull instancetype)requestWithCredentialIdentity:(nonnull ASPasswordCredentialIdentity *)credentialIdentity { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (ASCredentialRequestType)type { Stop(__func__); }
- (id<ASCredentialIdentity>)credentialIdentity { Stop(__func__); }
@end

@implementation ASPublicKeyCredentialClientData
- (nonnull instancetype)initWithChallenge:(nonnull NSData *)challenge origin:(nonnull NSString *)origin { Stop(__func__); }
- (NSData *)challenge { Stop(__func__); }
- (void)setChallenge:(NSData *)value { Stop(__func__); }
- (NSString *)origin { Stop(__func__); }
- (void)setOrigin:(NSString *)value { Stop(__func__); }
- (NSString *)topOrigin { Stop(__func__); }
- (void)setTopOrigin:(NSString *)value { Stop(__func__); }
- (ASPublicKeyCredentialClientDataCrossOriginValue)crossOrigin { Stop(__func__); }
- (void)setCrossOrigin:(ASPublicKeyCredentialClientDataCrossOriginValue)value { Stop(__func__); }
@end

@implementation ASSettingsHelper
+ (void)openCredentialProviderAppSettingsWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)openVerificationCodeAppSettingsWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)requestToTurnOnCredentialProviderExtensionWithCompletionHandler:(nonnull void (^)(BOOL))completionHandler { Stop(__func__); }
@end

@implementation ASWebAuthenticationSession
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL callbackURLScheme:(nullable NSString *)callbackURLScheme completionHandler:(nonnull ASWebAuthenticationSessionCompletionHandler)completionHandler { Stop(__func__); }
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL callback:(nonnull ASWebAuthenticationSessionCallback *)callback completionHandler:(nonnull ASWebAuthenticationSessionCompletionHandler)completionHandler { Stop(__func__); }
- (id<ASWebAuthenticationPresentationContextProviding>)presentationContextProvider { Stop(__func__); }
- (void)setPresentationContextProvider:(id<ASWebAuthenticationPresentationContextProviding>)value { Stop(__func__); }
- (BOOL)prefersEphemeralWebBrowserSession { Stop(__func__); }
- (void)setPrefersEphemeralWebBrowserSession:(BOOL)value { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)additionalHeaderFields { Stop(__func__); }
- (void)setAdditionalHeaderFields:(NSDictionary<NSString *,NSString *> *)value { Stop(__func__); }
- (BOOL)canStart { Stop(__func__); }
- (BOOL)start { Stop(__func__); }
- (void)cancel { Stop(__func__); }
@end

@implementation ASWebAuthenticationSessionCallback
+ (nonnull instancetype)callbackWithCustomScheme:(nonnull NSString *)customScheme { Stop(__func__); }
+ (nonnull instancetype)callbackWithHTTPSHost:(nonnull NSString *)host path:(nonnull NSString *)path { Stop(__func__); }
- (BOOL)matchesURL:(nonnull NSURL *)url { Stop(__func__); }
@end

@implementation ASWebAuthenticationSessionRequest
- (NSUUID *)UUID { Stop(__func__); }
- (NSURL *)URL { Stop(__func__); }
- (NSString *)callbackURLScheme { Stop(__func__); }
- (BOOL)shouldUseEphemeralSession { Stop(__func__); }
- (id<ASWebAuthenticationSessionRequestDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<ASWebAuthenticationSessionRequestDelegate>)value { Stop(__func__); }
- (NSDictionary<NSString *,NSString *> *)additionalHeaderFields { Stop(__func__); }
- (ASWebAuthenticationSessionCallback *)callback { Stop(__func__); }
- (void)cancelWithError:(nonnull NSError *)error { Stop(__func__); }
- (void)completeWithCallbackURL:(nonnull NSURL *)url { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation ASWebAuthenticationSessionWebBrowserSessionManager
+ (ASWebAuthenticationSessionWebBrowserSessionManager *)sharedManager { Stop(__func__); }
- (id<ASWebAuthenticationSessionWebBrowserSessionHandling>)sessionHandler { Stop(__func__); }
- (void)setSessionHandler:(id<ASWebAuthenticationSessionWebBrowserSessionHandling>)value { Stop(__func__); }
- (BOOL)wasLaunchedByAuthenticationServices { Stop(__func__); }
@end
