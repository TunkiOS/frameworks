#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSErrorDomain SAErrorDomain API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos);
enum SAErrorCode : NSInteger;
typedef enum SAErrorCode SAErrorCode;

enum __attribute__((ns_error_domain(SAErrorDomain))) API_AVAILABLE(ios(16.0), macos(13.0), watchos(10.1)) API_UNAVAILABLE(tvos) SAErrorCode : NSInteger {
    SAErrorNotAuthorized = 1,
    SAErrorNotAllowed,
    SAErrorInvalidArgument,
    SAErrorOperationFailed
};

#ifdef __cplusplus
}
#endif
