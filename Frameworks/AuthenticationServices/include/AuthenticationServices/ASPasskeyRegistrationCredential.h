#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASPasskeyRegistrationCredentialExtensionOutput;

#ifdef __cplusplus
extern "C" {
#endif

/// A new passkey, for the service to keep the public part of.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyRegistrationCredential : NSObject <ASAuthorizationCredential>
/// A passkey.
- (nonnull instancetype)initWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject;
/// A passkey, with the answers of extensions.
- (nonnull instancetype)initWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject extensionOutput:(nullable ASPasskeyRegistrationCredentialExtensionOutput *)extensionOutput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// Makes a passkey.
+ (nonnull instancetype)credentialWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject;
/// The domain the passkey is for.
@property (readonly, nonatomic) NSString * _Nonnull relyingParty;
/// What the service asked with.
@property (readonly, nonatomic) NSData * _Nonnull clientDataHash;
/// Which passkey it is.
@property (readonly, nonatomic) NSData * _Nonnull credentialID;
/// The new passkey's public key, as WebAuthn has it.
@property (readonly, nonatomic) NSData * _Nonnull attestationObject;
/// What extensions answer.
@property (copy, nonatomic, nullable) ASPasskeyRegistrationCredentialExtensionOutput *extensionOutput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
