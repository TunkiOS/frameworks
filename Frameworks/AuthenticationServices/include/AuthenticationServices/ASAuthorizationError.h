#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain _Nonnull ASAuthorizationErrorDomain API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0));
enum ASAuthorizationError : NSInteger;
typedef enum ASAuthorizationError ASAuthorizationError;

enum __attribute__((ns_error_domain(ASAuthorizationErrorDomain))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0)) ASAuthorizationError : NSInteger {
    ASAuthorizationErrorUnknown = 1000,
    ASAuthorizationErrorCanceled = 1001,
    ASAuthorizationErrorInvalidResponse = 1002,
    ASAuthorizationErrorNotHandled = 1003,
    ASAuthorizationErrorFailed = 1004,
    ASAuthorizationErrorNotInteractive API_AVAILABLE(ios(15.0), macos(12.0)) API_UNAVAILABLE(tvos, watchos) = 1005,
    ASAuthorizationErrorMatchedExcludedCredential API_AVAILABLE(ios(18.0), macos(15.0), visionos(2.0)) = 1006,
    ASAuthorizationErrorCredentialImport API_AVAILABLE(ios(18.2), macos(15.2), visionos(2.2)) = 1007,
    ASAuthorizationErrorCredentialExport API_AVAILABLE(ios(18.2), macos(15.2), visionos(2.2)) = 1008,
    ASAuthorizationErrorPreferSignInWithApple API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)) = 1009,
    ASAuthorizationErrorDeviceNotConfiguredForPasskeyCreation API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)) = 1010
};

#ifdef __cplusplus
}
#endif
