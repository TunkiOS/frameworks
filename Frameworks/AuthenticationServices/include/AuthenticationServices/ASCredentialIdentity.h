#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

@class ASCredentialServiceIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

/// Who can sign in to something, without the secret that does it.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@protocol ASCredentialIdentity <NSObject>
/// What the identity signs in to.
@property (readonly, nonatomic, strong) ASCredentialServiceIdentifier * _Nonnull serviceIdentifier;
/// The name of the person's account.
@property (readonly, copy, nonatomic) NSString * _Nonnull user;
/// What the program knows the identity by, if anything.
@property (readonly, copy, nonatomic, nullable) NSString *recordIdentifier;
/// Which identities to suggest first: those with a higher rank.
@property (nonatomic) NSInteger rank;
@end

#ifdef __cplusplus
}
#endif
