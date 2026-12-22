#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASPasskeyRegistrationCredentialExtensionOutput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyRegistrationCredential : NSObject <ASAuthorizationCredential>
- (nonnull instancetype)initWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject;
- (nonnull instancetype)initWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject extensionOutput:(nullable ASPasskeyRegistrationCredentialExtensionOutput *)extensionOutput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull instancetype)credentialWithRelyingParty:(nonnull NSString *)relyingParty clientDataHash:(nonnull NSData *)clientDataHash credentialID:(nonnull NSData *)credentialID attestationObject:(nonnull NSData *)attestationObject;
@property (readonly, nonatomic) NSString * _Nonnull relyingParty;
@property (readonly, nonatomic) NSData * _Nonnull clientDataHash;
@property (readonly, nonatomic) NSData * _Nonnull credentialID;
@property (readonly, nonatomic) NSData * _Nonnull attestationObject;
@property (copy, nonatomic, nullable) ASPasskeyRegistrationCredentialExtensionOutput *extensionOutput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
