#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macos(10.15), tvos(15.0), watchos(6.0))
@interface ASPasswordCredential : NSObject <ASAuthorizationCredential>
- (nonnull instancetype)initWithUser:(nonnull NSString *)user password:(nonnull NSString *)password;
+ (nonnull instancetype)credentialWithUser:(nonnull NSString *)user password:(nonnull NSString *)password;
@property (readonly, copy, nonatomic) NSString * _Nonnull user;
@property (readonly, copy, nonatomic) NSString * _Nonnull password;
@end

#ifdef __cplusplus
}
#endif
