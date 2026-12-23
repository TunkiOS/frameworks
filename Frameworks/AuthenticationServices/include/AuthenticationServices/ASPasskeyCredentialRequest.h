#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialConstants.h>
#import <AuthenticationServices/ASCredentialRequest.h>
#import <AuthenticationServices/ASPasskeyCredentialIdentity.h>

@class ASAuthorizationPlatformPublicKeyCredentialDescriptor;
@class ASPasskeyAssertionCredentialExtensionInput;
@class ASPasskeyRegistrationCredentialExtensionInput;

#ifdef __cplusplus
extern "C" {
#endif

/// Asks for a signature by a passkey, or for a new passkey.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyCredentialRequest : NSObject <ASCredentialRequest>
- (nonnull instancetype)init __attribute__((unavailable));
/// A request for a signature by the passkey of an identity, which it copies.
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms __attribute__((swift_private));
/// A request for a signature, with extensions.
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms assertionExtensionInput:(nullable ASPasskeyAssertionCredentialExtensionInput *)assertionExtensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
/// A request for a new passkey, with extensions.
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms registrationExtensionInput:(nullable ASPasskeyRegistrationCredentialExtensionInput *)registrationExtensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
/// Makes a request for a signature.
+ (nonnull instancetype)requestWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms;
/// What is to be signed.
@property (readonly, nonatomic) NSData * _Nonnull clientDataHash;
/// Whether the person must prove who they are.
@property (nonatomic) ASAuthorizationPublicKeyCredentialUserVerificationPreference _Nonnull userVerificationPreference;
/// The algorithms that the service takes, by their COSE numbers.
@property (readonly, nonatomic) NSArray<NSNumber *> *supportedAlgorithms __attribute__((swift_private));
/// Passkeys that the person has already.
@property (readonly, nonatomic, nullable) NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> *excludedCredentials API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0));
/// What extensions ask for with a signature.
@property (readonly, nonatomic, nullable) ASPasskeyAssertionCredentialExtensionInput *assertionExtensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// What extensions ask for with a new passkey.
@property (readonly, nonatomic, nullable) ASPasskeyRegistrationCredentialExtensionInput *registrationExtensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
