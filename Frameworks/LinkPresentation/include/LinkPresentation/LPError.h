#pragma once
#include <os/availability.h>
#import <LinkPresentation/LPFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const NSErrorDomain LPErrorDomain API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0), tvos(13.0), watchos(9.0));
enum LPErrorCode : NSInteger;
typedef enum LPErrorCode LPErrorCode;

enum __attribute__((ns_error_domain(LPErrorDomain))) API_AVAILABLE(macos(10.15), ios(13.0), visionos(1.0), tvos(13.0), watchos(9.0)) LPErrorCode : NSInteger {
    LPErrorUnknown = 1,
    LPErrorMetadataFetchFailed,
    LPErrorMetadataFetchCancelled,
    LPErrorMetadataFetchTimedOut,
    LPErrorMetadataFetchNotAllowed API_AVAILABLE(macos(14.0), ios(17.0), visionos(1.0), tvos(17.0), watchos(10.0))
};

#ifdef __cplusplus
}
#endif
