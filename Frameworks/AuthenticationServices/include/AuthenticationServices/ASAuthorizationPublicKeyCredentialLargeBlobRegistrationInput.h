#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement : NSInteger;
typedef enum ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement;

enum API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos) __attribute__((swift_private)) ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement : NSInteger {
    ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirementRequired,
    ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirementPreferred
};

__attribute__((swift_private)) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASAuthorizationPublicKeyCredentialLargeBlobRegistrationInput : NSObject
- (nonnull instancetype)initWithSupportRequirement:(ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement)requirement;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (nonatomic) ASAuthorizationPublicKeyCredentialLargeBlobSupportRequirement supportRequirement;
@end

#ifdef __cplusplus
}
#endif
