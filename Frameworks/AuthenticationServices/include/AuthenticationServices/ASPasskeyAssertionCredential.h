#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASPasskeyAssertionCredentialExtensionOutput;

#ifdef __cplusplus
extern "C" {
#endif

/// The answer to a service, signed by a passkey.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyAssertionCredential : NSObject <ASAuthorizationCredential>
/// An answer.
- (nonnull instancetype)initWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID;
/// An answer, with those of extensions.
- (nonnull instancetype)initWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID extensionOutput:(nullable ASPasskeyAssertionCredentialExtensionOutput *)extensionOutput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
/// Makes an answer.
+ (nonnull instancetype)credentialWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID;
/// What the service knows the person by.
@property (readonly, copy, nonatomic) NSData * _Nonnull userHandle;
/// The domain the passkey is for.
@property (readonly, copy, nonatomic) NSString * _Nonnull relyingParty;
/// The signature.
@property (readonly, copy, nonatomic) NSData * _Nonnull signature;
/// What the service asked with.
@property (readonly, copy, nonatomic) NSData * _Nonnull clientDataHash;
/// What was signed besides.
@property (readonly, copy, nonatomic) NSData * _Nonnull authenticatorData;
/// Which passkey it is.
@property (readonly, copy, nonatomic) NSData * _Nonnull credentialID;
/// What extensions answer.
@property (copy, nonatomic, nullable) ASPasskeyAssertionCredentialExtensionOutput *extensionOutput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
