#pragma once
#include <os/availability.h>
#import <WebKit/WebKitAvailability.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const DOMXPathException API_DEPRECATED("No longer supported.", macos(10.4, 10.14));

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) DOMXPathExceptionCode {
    DOM_INVALID_EXPRESSION_ERR = 51,
    DOM_TYPE_ERR = 52
};

#ifdef __cplusplus
}
#endif
