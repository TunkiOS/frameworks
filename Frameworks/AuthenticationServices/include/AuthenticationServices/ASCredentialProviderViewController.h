#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCredentialProviderExtensionContext.h>
#import <AuthenticationServices/ASCredentialServiceIdentifier.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASOneTimeCodeCredentialIdentity.h>
#import <AuthenticationServices/ASPasswordCredentialIdentity.h>
#import <Foundation/Foundation.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialRegistrationRequest.h>
#import <AuthenticationServices/ASCredentialRequest.h>
#import <AuthenticationServices/ASPasskeyCredentialRequestParameters.h>
#import <AuthenticationServices/ASGeneratePasswordsRequest.h>
#import <AuthenticationServices/ASSavePasswordRequest.h>

@class ASPasskeyCredentialRequest;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASCredentialProviderViewController : NSViewController
@property (readonly, nonatomic, strong) ASCredentialProviderExtensionContext * _Nonnull extensionContext;
- (void)prepareCredentialListForServiceIdentifiers:(nonnull NSArray<ASCredentialServiceIdentifier *> *)serviceIdentifiers;
- (void)prepareCredentialListForServiceIdentifiers:(nonnull NSArray<ASCredentialServiceIdentifier *> *)serviceIdentifiers requestParameters:(nonnull ASPasskeyCredentialRequestParameters *)requestParameters API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)prepareOneTimeCodeCredentialListForServiceIdentifiers:(nonnull NSArray<ASCredentialServiceIdentifier *> *)serviceIdentifiers API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
- (void)provideCredentialWithoutUserInteractionForIdentity:(nonnull ASPasswordCredentialIdentity *)credentialIdentity API_DEPRECATED("No longer supported.", ios(12.0, 17.0), macos(11.0, 14.0));
- (void)provideCredentialWithoutUserInteractionForRequest:(nonnull id<ASCredentialRequest>)credentialRequest API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)prepareInterfaceToProvideCredentialForIdentity:(nonnull ASPasswordCredentialIdentity *)credentialIdentity API_DEPRECATED("No longer supported.", ios(12.0, 17.0), macos(11.0, 14.0));
- (void)prepareInterfaceToProvideCredentialForRequest:(nonnull id<ASCredentialRequest>)credentialRequest API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)prepareInterfaceForExtensionConfiguration;
- (void)prepareInterfaceForPasskeyRegistration:(nonnull id<ASCredentialRequest>)registrationRequest API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)performPasskeyRegistrationWithoutUserInteractionIfPossible:(nonnull ASPasskeyCredentialRequest *)registrationRequest __attribute__((swift_name("performWithoutUserInteractionIfPossible(passkeyRegistration:)"))) API_AVAILABLE(macos(15.0), ios(18.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
- (void)reportPublicKeyCredentialUpdateForRelyingParty:(nonnull NSString *)relyingParty userHandle:(nonnull NSData *)userHandle newName:(nonnull NSString *)newName;
- (void)reportUnknownPublicKeyCredentialForRelyingParty:(nonnull NSString *)relyingParty credentialID:(nonnull NSData *)credentialID;
- (void)reportAllAcceptedPublicKeyCredentialsForRelyingParty:(nonnull NSString *)relyingParty userHandle:(nonnull NSData *)userHandle acceptedCredentialIDs:(nonnull NSArray<NSData *> *)acceptedCredentialIDs;
- (void)reportUnusedPasswordCredentialForDomain:(nonnull NSString *)domain userName:(nonnull NSString *)userName;
- (void)performSavePasswordRequestWithoutUserInteractionIfPossible:(nonnull ASSavePasswordRequest *)savePasswordRequest __attribute__((swift_name("performWithoutUserInteractionIfPossible(savePasswordRequest:)"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)prepareInterfaceForSavePasswordRequest:(nonnull ASSavePasswordRequest *)savePasswordRequest __attribute__((swift_name("prepareInterface(for:)"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)performGeneratePasswordsRequestWithoutUserInteraction:(nonnull ASGeneratePasswordsRequest *)generatePasswordsRequest __attribute__((swift_name("performWithoutUserInteraction(generatePasswordsRequest:)"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos);
- (void)prepareInterfaceForGeneratePasswordsRequest:(nonnull ASGeneratePasswordsRequest *)generatePasswordsRequest __attribute__((swift_name("prepareInterface(for:)"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
