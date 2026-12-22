#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASAuthorization.h>
#import <AuthenticationServices/ASAuthorizationCredential.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationSingleSignOnCredential : NSObject <ASAuthorizationCredential>
@property (readonly, copy, nonatomic, nullable) NSString *state;
@property (readonly, copy, nonatomic, nullable) NSData *accessToken;
@property (readonly, copy, nonatomic, nullable) NSData *identityToken;
@property (readonly, copy, nonatomic) NSArray<ASAuthorizationScope> * _Nonnull authorizedScopes;
@property (readonly, copy, nonatomic, nullable) NSHTTPURLResponse *authenticatedResponse;
@property (readonly, nonatomic) NSArray *privateKeys __attribute__((swift_private)) API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos);
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
