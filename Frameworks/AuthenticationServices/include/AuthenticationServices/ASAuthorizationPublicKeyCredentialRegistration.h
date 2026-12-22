#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASPublicKeyCredential.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0), tvos(16.0)) API_UNAVAILABLE(watchos)
@protocol ASAuthorizationPublicKeyCredentialRegistration <ASPublicKeyCredential>
@property (readonly, copy, nonatomic, nullable) NSData *rawAttestationObject;
@end

#ifdef __cplusplus
}
#endif
