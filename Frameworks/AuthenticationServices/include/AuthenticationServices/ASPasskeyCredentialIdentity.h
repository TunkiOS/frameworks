#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCredentialIdentity.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Who has a passkey for something.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyCredentialIdentity : NSObject <NSCopying, NSSecureCoding, ASCredentialIdentity>
- (nonnull instancetype)init __attribute__((unavailable));
/// An identity with rank 0.
- (nonnull instancetype)initWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier userName:(nonnull NSString *)userName credentialID:(nonnull NSData *)credentialID userHandle:(nonnull NSData *)userHandle recordIdentifier:(nullable NSString *)recordIdentifier __attribute__((swift_private));
/// Makes an identity with rank 0.
+ (nonnull instancetype)identityWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier userName:(nonnull NSString *)userName credentialID:(nonnull NSData *)credentialID userHandle:(nonnull NSData *)userHandle recordIdentifier:(nullable NSString *)recordIdentifier;
/// The domain the passkey is for.
@property (readonly, copy, nonatomic) NSString * _Nonnull relyingPartyIdentifier;
/// The name of the person's account.
@property (readonly, copy, nonatomic) NSString * _Nonnull userName;
/// Which passkey it is.
@property (readonly, copy, nonatomic) NSData * _Nonnull credentialID;
/// What the service knows the person by.
@property (readonly, copy, nonatomic) NSData * _Nonnull userHandle;
/// What the program knows the identity by, if anything.
@property (readonly, copy, nonatomic, nullable) NSString *recordIdentifier;
/// Which identities to suggest first: those with a higher rank.
@property (nonatomic) NSInteger rank;
@end

#ifdef __cplusplus
}
#endif
