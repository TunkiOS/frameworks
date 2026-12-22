#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>
#import <AuthenticationServices/ASCredentialIdentity.h>

@class ASCredentialServiceIdentifier;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASPasswordCredentialIdentity : NSObject <NSCopying, NSSecureCoding, ASCredentialIdentity>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier user:(nonnull NSString *)user recordIdentifier:(nullable NSString *)recordIdentifier __attribute__((objc_designated_initializer));
+ (nonnull instancetype)identityWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier user:(nonnull NSString *)user recordIdentifier:(nullable NSString *)recordIdentifier;
@property (readonly, nonatomic, strong) ASCredentialServiceIdentifier * _Nonnull serviceIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull user;
@property (readonly, copy, nonatomic, nullable) NSString *recordIdentifier;
@property (nonatomic) NSInteger rank;
@end

#ifdef __cplusplus
}
#endif
