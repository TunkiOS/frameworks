#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialAssertion.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationPublicKeyCredentialPRFAssertionOutput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialAssertion : NSObject <ASAuthorizationPublicKeyCredentialAssertion>
@property (readonly, nonatomic) BOOL appID API_AVAILABLE(ios(17.5), macos(14.5));
@property (readonly, nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFAssertionOutput *prf __attribute__((swift_private)) API_AVAILABLE(ios(26.4), macos(26.4));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
