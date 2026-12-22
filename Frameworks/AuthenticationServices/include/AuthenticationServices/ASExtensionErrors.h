#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos) extern const NSErrorDomain ASExtensionErrorDomain;
enum ASExtensionErrorCode : NSInteger;
typedef enum ASExtensionErrorCode ASExtensionErrorCode;

enum __attribute__((ns_error_domain(ASExtensionErrorDomain))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos) ASExtensionErrorCode : NSInteger {
    ASExtensionErrorCodeFailed = 0,
    ASExtensionErrorCodeUserCanceled = 1,
    ASExtensionErrorCodeUserInteractionRequired = 100,
    ASExtensionErrorCodeCredentialIdentityNotFound = 101,
    ASExtensionErrorCodeMatchedExcludedCredential API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) = 102
};
__attribute__((visibility("default"))) extern const NSErrorUserInfoKey ASExtensionLocalizedFailureReasonErrorKey API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos);

#ifdef __cplusplus
}
#endif
