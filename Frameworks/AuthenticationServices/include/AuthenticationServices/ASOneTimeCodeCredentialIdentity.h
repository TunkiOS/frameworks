#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCredentialIdentity.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASCredentialServiceIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

/// Who has one-time codes for something.
__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASOneTimeCodeCredentialIdentity : NSObject <NSCopying, NSSecureCoding, ASCredentialIdentity>
- (nonnull instancetype)init __attribute__((unavailable));
/// An identity with rank 0.
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier label:(nonnull NSString *)label recordIdentifier:(nullable NSString *)recordIdentifier;
/// The name of the person's account, which is also its user.
@property (readonly, copy, nonatomic) NSString * _Nonnull label;
@end

#ifdef __cplusplus
}
#endif
