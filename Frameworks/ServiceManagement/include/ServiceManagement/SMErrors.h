#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <xpc/xpc.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) __attribute__((visibility("default"))) extern const CFStringRef kSMErrorDomainIPC;
API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) __attribute__((visibility("default"))) extern const CFStringRef kSMErrorDomainFramework;
API_DEPRECATED("No longer supported.", macos(10.6, 10.10)) __attribute__((visibility("default"))) extern const CFStringRef kSMErrorDomainLaunchd;

enum {
    kSMErrorInternalFailure = 2,
    kSMErrorInvalidSignature,
    kSMErrorAuthorizationFailure,
    kSMErrorToolNotValid,
    kSMErrorJobNotFound,
    kSMErrorServiceUnavailable,
    kSMErrorJobPlistNotFound,
    kSMErrorJobMustBeEnabled,
    kSMErrorInvalidPlist,
    kSMErrorLaunchDeniedByUser,
    kSMErrorAlreadyRegistered
};

#ifdef __cplusplus
}
#endif
