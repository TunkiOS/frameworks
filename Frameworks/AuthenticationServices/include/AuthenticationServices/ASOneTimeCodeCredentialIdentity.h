#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCredentialIdentity.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASCredentialServiceIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASOneTimeCodeCredentialIdentity : NSObject <NSCopying, NSSecureCoding, ASCredentialIdentity>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier label:(nonnull NSString *)label recordIdentifier:(nullable NSString *)recordIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull label;
@end

#ifdef __cplusplus
}
#endif
