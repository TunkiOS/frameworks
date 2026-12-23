#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A one-time code.
__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASOneTimeCodeCredential : NSObject <ASAuthorizationCredential>
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes a credential.
+ (nonnull instancetype)credentialWithCode:(nonnull NSString *)code;
/// A credential.
- (nonnull instancetype)initWithCode:(nonnull NSString *)code __attribute__((objc_designated_initializer));
/// The code.
@property (readonly, copy, nonatomic) NSString * _Nonnull code;
@end

#ifdef __cplusplus
}
#endif
