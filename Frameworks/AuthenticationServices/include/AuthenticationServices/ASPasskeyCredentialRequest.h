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

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyCredentialRequest : NSObject <ASCredentialRequest>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms __attribute__((swift_private));
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms assertionExtensionInput:(nullable ASPasskeyAssertionCredentialExtensionInput *)assertionExtensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
- (nonnull instancetype)initWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms registrationExtensionInput:(nullable ASPasskeyRegistrationCredentialExtensionInput *)registrationExtensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(watchos, tvos);
+ (nonnull instancetype)requestWithCredentialIdentity:(nonnull ASPasskeyCredentialIdentity *)credentialIdentity clientDataHash:(nonnull NSData *)clientDataHash userVerificationPreference:(nonnull ASAuthorizationPublicKeyCredentialUserVerificationPreference)userVerificationPreference supportedAlgorithms:(nonnull NSArray<NSNumber *> *)supportedAlgorithms;
@property (readonly, nonatomic) NSData * _Nonnull clientDataHash;
@property (nonatomic) ASAuthorizationPublicKeyCredentialUserVerificationPreference _Nonnull userVerificationPreference;
@property (readonly, nonatomic) NSArray<NSNumber *> *supportedAlgorithms __attribute__((swift_private));
@property (readonly, nonatomic, nullable) NSArray<ASAuthorizationPlatformPublicKeyCredentialDescriptor *> *excludedCredentials API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0));
@property (readonly, nonatomic, nullable) ASPasskeyAssertionCredentialExtensionInput *assertionExtensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, nullable) ASPasskeyRegistrationCredentialExtensionInput *registrationExtensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
