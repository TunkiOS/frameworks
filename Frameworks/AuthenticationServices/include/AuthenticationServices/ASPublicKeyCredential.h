#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <AuthenticationServices/ASCOSEConstants.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(watchos)
@protocol ASPublicKeyCredential <ASAuthorizationCredential>
@property (readonly, copy, nonatomic) NSData * _Nonnull rawClientDataJSON;
@property (readonly, copy, nonatomic) NSData * _Nonnull credentialID;
@end

#ifdef __cplusplus
}
#endif
