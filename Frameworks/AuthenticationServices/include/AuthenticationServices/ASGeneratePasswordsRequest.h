#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <AuthenticationServices/ASCredentialServiceIdentifier.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.2), visionos(26.2)) API_UNAVAILABLE(macos, tvos, watchos)
@interface ASGeneratePasswordsRequest : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) ASCredentialServiceIdentifier * _Nonnull serviceIdentifier;
@property (readonly, nonatomic, nullable) NSString *passwordFieldPasswordRules;
@property (readonly, nonatomic, nullable) NSString *confirmPasswordFieldPasswordRules;
@property (readonly, nonatomic, nullable) NSString *passwordRulesFromQuirks;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithServiceIdentifier:(nonnull ASCredentialServiceIdentifier *)serviceIdentifier passwordFieldPasswordRules:(nullable NSString *)passwordFieldPasswordRules confirmPasswordFieldPasswordRules:(nullable NSString *)confirmPasswordFieldPasswordRules passwordRulesFromQuirks:(nullable NSString *)passwordRulesFromQuirks;
@end

#ifdef __cplusplus
}
#endif
