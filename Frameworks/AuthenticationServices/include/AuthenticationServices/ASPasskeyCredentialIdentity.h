#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCredentialIdentity.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasskeyCredentialIdentity : NSObject <NSCopying, NSSecureCoding, ASCredentialIdentity>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier userName:(nonnull NSString *)userName credentialID:(nonnull NSData *)credentialID userHandle:(nonnull NSData *)userHandle recordIdentifier:(nullable NSString *)recordIdentifier __attribute__((swift_private));
+ (nonnull instancetype)identityWithRelyingPartyIdentifier:(nonnull NSString *)relyingPartyIdentifier userName:(nonnull NSString *)userName credentialID:(nonnull NSData *)credentialID userHandle:(nonnull NSData *)userHandle recordIdentifier:(nullable NSString *)recordIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull relyingPartyIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull userName;
@property (readonly, copy, nonatomic) NSData * _Nonnull credentialID;
@property (readonly, copy, nonatomic) NSData * _Nonnull userHandle;
@property (readonly, copy, nonatomic, nullable) NSString *recordIdentifier;
@property (nonatomic) NSInteger rank;
@end

#ifdef __cplusplus
}
#endif
