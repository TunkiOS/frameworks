#pragma once
#include <os/availability.h>
#import <AccessoryAccess/AADefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain AAErrorDomain API_AVAILABLE(macos(27.0));
enum AAErrorCode : NSInteger;
typedef enum AAErrorCode AAErrorCode;

enum __attribute__((ns_error_domain(AAErrorDomain))) API_AVAILABLE(macos(27.0)) AAErrorCode : NSInteger {
    AAErrorCodeInternal __attribute__((swift_name("internalError"))) = 1,
    AAErrorCodeAccessoryListenerAlreadyRegistered = 2,
    AAErrorCodeAccessoryNotAccessible = 3,
    AAErrorCodeInvalidAccessoryState = 4
};

#ifdef __cplusplus
}
#endif
