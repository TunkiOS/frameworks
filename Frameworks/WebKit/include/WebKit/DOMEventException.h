#pragma once
#include <os/availability.h>
#import <WebKit/WebKitAvailability.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const DOMEventException API_DEPRECATED("No longer supported.", macos(10.4, 10.14));

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) DOMEventExceptionCode {
    DOM_UNSPECIFIED_EVENT_TYPE_ERR = 0
};

#ifdef __cplusplus
}
#endif
