#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>
#import <AuthenticationServices/ASCredentialIdentity.h>

@class ASCredentialServiceIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

/// Who has a password for something.
__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasswordCredentialIdentity : NSObject <NSCopying, NSSecureCoding, ASCredentialIdentity>
- (nonnull instancetype)init __attribute__((unavailable));
/// An identity with rank 0.
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier user:(nonnull NSString *)user recordIdentifier:(nullable NSString *)recordIdentifier __attribute__((objc_designated_initializer));
/// Makes an identity with rank 0.
+ (nonnull instancetype)identityWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier user:(nonnull NSString *)user recordIdentifier:(nullable NSString *)recordIdentifier;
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
