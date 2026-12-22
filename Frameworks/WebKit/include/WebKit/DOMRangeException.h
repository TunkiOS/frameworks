#pragma once
#include <os/availability.h>
#import <WebKit/WebKitAvailability.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const DOMRangeException API_DEPRECATED("No longer supported.", macos(10.4, 10.14));

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) DOMRangeExceptionCode {
    DOM_BAD_BOUNDARYPOINTS_ERR = 1,
    DOM_INVALID_NODE_TYPE_ERR = 2
};

#ifdef __cplusplus
}
#endif
