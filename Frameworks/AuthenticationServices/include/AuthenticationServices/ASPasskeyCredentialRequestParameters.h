#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialConstants.h>
#import <Foundation/Foundation.h>

@class ASPasskeyAssertionCredentialExtensionInput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyCredentialRequestParameters : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSString * _Nonnull relyingPartyIdentifier;
@property (readonly, copy, nonatomic) NSData * _Nonnull clientDataHash;
@property (readonly, copy, nonatomic) ASAuthorizationPublicKeyCredentialUserVerificationPreference _Nonnull userVerificationPreference;
@property (readonly, copy, nonatomic) NSArray<NSData *> * _Nonnull allowedCredentials;
@property (readonly, nonatomic, nullable) ASPasskeyAssertionCredentialExtensionInput *extensionInput __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
