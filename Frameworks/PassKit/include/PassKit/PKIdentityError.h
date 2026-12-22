#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSErrorDomain PKIdentityErrorDomain API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos);
enum PKIdentityError : NSInteger;
typedef enum PKIdentityError PKIdentityError;

enum __attribute__((ns_error_domain(PKIdentityErrorDomain))) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos) PKIdentityError : NSInteger {
    PKIdentityErrorUnknown = 0,
    PKIdentityErrorNotSupported = 1,
    PKIdentityErrorCancelled = 2,
    PKIdentityErrorNetworkUnavailable = 3,
    PKIdentityErrorNoElementsRequested = 4,
    PKIdentityErrorRequestAlreadyInProgress = 5,
    PKIdentityErrorInvalidNonce = 6,
    PKIdentityErrorInvalidElement = 7,
    PKIdentityErrorRegionNotSupported API_AVAILABLE(ios(18.0)) = 8
};

#ifdef __cplusplus
}
#endif
