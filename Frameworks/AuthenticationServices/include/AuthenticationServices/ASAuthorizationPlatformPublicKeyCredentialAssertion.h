#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialAssertion.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialConstants.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationPublicKeyCredentialPRFAssertionOutput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@interface ASAuthorizationPlatformPublicKeyCredentialAssertion : NSObject <ASAuthorizationPublicKeyCredentialAssertion>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) ASAuthorizationPublicKeyCredentialAttachment attachment API_AVAILABLE(ios(16.6), macos(13.5)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, nullable) ASAuthorizationPublicKeyCredentialLargeBlobAssertionOutput *largeBlob __attribute__((swift_private)) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFAssertionOutput *prf __attribute__((swift_private)) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
