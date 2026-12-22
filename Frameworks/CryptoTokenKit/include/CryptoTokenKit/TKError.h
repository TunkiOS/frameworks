#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CryptoTokenKit/TKBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull TKErrorDomain API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0), watchos(2.0));
enum TKErrorCode : NSInteger;
typedef enum TKErrorCode TKErrorCode API_AVAILABLE(macos(10.10), ios(9.0), tvos(9.0), watchos(2.0));

enum __attribute__((ns_error_domain(TKErrorDomain))) TKErrorCode : NSInteger {
    TKErrorCodeNotImplemented = -1,
    TKErrorCodeCommunicationError = -2,
    TKErrorCodeCorruptedData = -3,
    TKErrorCodeCanceledByUser = -4,
    TKErrorCodeAuthenticationFailed = -5,
    TKErrorCodeObjectNotFound = -6,
    TKErrorCodeTokenNotFound = -7,
    TKErrorCodeBadParameter = -8,
    TKErrorCodeAuthenticationNeeded = -9,
    TKErrorCodeInvalidatedDeviceKey API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) = -10,
    TKErrorAuthenticationFailed API_DEPRECATED("No longer supported.", macos(10.10, 10.11), ios(9.0, 9.0), tvos(9.0, 9.0), watchos(2.0, 2.0)) = TKErrorCodeAuthenticationFailed,
    TKErrorObjectNotFound API_DEPRECATED("No longer supported.", macos(10.10, 10.11), ios(9.0, 9.0), tvos(9.0, 9.0), watchos(2.0, 2.0)) = TKErrorCodeObjectNotFound,
    TKErrorTokenNotFound API_DEPRECATED("No longer supported.", macos(10.10, 10.11), ios(9.0, 9.0), tvos(9.0, 9.0), watchos(2.0, 2.0)) = TKErrorCodeTokenNotFound
};

#ifdef __cplusplus
}
#endif
