#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

/// Asks a program that keeps credentials for one.
@protocol ASCredentialIdentity;

#ifdef __cplusplus
extern "C" {
#endif

/// What a request is for.
enum __attribute__((enum_extensibility(open))) ASCredentialRequestType : NSInteger;
typedef enum ASCredentialRequestType ASCredentialRequestType;

/// What a request is for.
enum API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos) ASCredentialRequestType : NSInteger {
    ASCredentialRequestTypePassword = 0,
    ASCredentialRequestTypePasskeyAssertion,
    ASCredentialRequestTypePasskeyRegistration API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos),
    ASCredentialRequestTypeOneTimeCode API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos)
};

/// Asks a program that keeps credentials for one.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@protocol ASCredentialRequest <NSObject, NSSecureCoding, NSCopying>
/// What the request is for.
@property (readonly, nonatomic) ASCredentialRequestType type;
/// Whom the credential is for.
@property (readonly, nonatomic) id<ASCredentialIdentity> _Nonnull credentialIdentity;
@end

#ifdef __cplusplus
}
#endif
