#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationPublicKeyCredentialRegistration.h>
#import <AuthenticationServices/ASAuthorizationSecurityKeyPublicKeyCredentialDescriptor.h>
#import <Foundation/Foundation.h>

@class ASAuthorizationPublicKeyCredentialPRFRegistrationOutput;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationSecurityKeyPublicKeyCredentialRegistration : NSObject <ASAuthorizationPublicKeyCredentialRegistration>
@property (readonly, nonatomic) NSArray<ASAuthorizationSecurityKeyPublicKeyCredentialDescriptorTransport> * _Nonnull transports API_AVAILABLE(ios(17.5), macos(14.5));
@property (readonly, nonatomic, nullable) ASAuthorizationPublicKeyCredentialPRFRegistrationOutput *prf __attribute__((swift_private)) API_AVAILABLE(ios(26.4), macos(26.4));
@end

#ifdef __cplusplus
}
#endif
