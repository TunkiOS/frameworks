#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A user name with its password.
__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macos(10.15), tvos(15.0), watchos(6.0))
@interface ASPasswordCredential : NSObject <ASAuthorizationCredential>
/// A credential.
- (nonnull instancetype)initWithUser:(nonnull NSString *)user password:(nonnull NSString *)password;
/// Makes a credential.
+ (nonnull instancetype)credentialWithUser:(nonnull NSString *)user password:(nonnull NSString *)password;
/// The user name.
@property (readonly, copy, nonatomic) NSString * _Nonnull user;
/// The password.
@property (readonly, copy, nonatomic) NSString * _Nonnull password;
@end

#ifdef __cplusplus
}
#endif
