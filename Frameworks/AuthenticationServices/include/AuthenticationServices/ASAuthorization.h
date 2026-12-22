#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

typedef NSString *ASAuthorizationScope API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0)) __attribute__((swift_name("ASAuthorization.Scope"))) __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const ASAuthorizationScope _Nonnull ASAuthorizationScopeFullName API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
__attribute__((visibility("default"))) extern const ASAuthorizationScope _Nonnull ASAuthorizationScopeEmail API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
@protocol ASAuthorizationProvider;
@protocol ASAuthorizationCredential;

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0))
@interface ASAuthorization : NSObject
@property (readonly, nonatomic, strong) id<ASAuthorizationProvider> _Nonnull provider;
@property (readonly, nonatomic, strong) id<ASAuthorizationCredential> _Nonnull credential;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
