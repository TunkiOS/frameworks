#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASPasskeyAssertionCredentialExtensionOutput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyAssertionCredential : NSObject <ASAuthorizationCredential>
- (nonnull instancetype)initWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID;
- (nonnull instancetype)initWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID extensionOutput:(nullable ASPasskeyAssertionCredentialExtensionOutput *)extensionOutput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull instancetype)credentialWithUserHandle:(nonnull NSData *)userHandle relyingParty:(nonnull NSString *)relyingParty signature:(nonnull NSData *)signature clientDataHash:(nonnull NSData *)clientDataHash authenticatorData:(nonnull NSData *)authenticatorData credentialID:(nonnull NSData *)credentialID;
@property (readonly, copy, nonatomic) NSData * _Nonnull userHandle;
@property (readonly, copy, nonatomic) NSString * _Nonnull relyingParty;
@property (readonly, copy, nonatomic) NSData * _Nonnull signature;
@property (readonly, copy, nonatomic) NSData * _Nonnull clientDataHash;
@property (readonly, copy, nonatomic) NSData * _Nonnull authenticatorData;
@property (readonly, copy, nonatomic) NSData * _Nonnull credentialID;
@property (copy, nonatomic, nullable) ASPasskeyAssertionCredentialExtensionOutput *extensionOutput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
