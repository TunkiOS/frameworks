#pragma once
#include <os/availability.h>
#import <WebKit/WebKitAvailability.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *WebKitErrorDomain API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *const WebKitErrorMIMETypeKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *const WebKitErrorPlugInNameKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *const WebKitErrorPlugInPageURLStringKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));

enum API_DEPRECATED("No longer supported.", macos(10.3, 10.14)) {
    WebKitErrorCannotShowMIMEType = 100,
    WebKitErrorCannotShowURL = 101,
    WebKitErrorFrameLoadInterruptedByPolicyChange = 102
};

enum API_DEPRECATED("No longer supported.", macos(10.3, 10.14)) {
    WebKitErrorCannotFindPlugIn = 200,
    WebKitErrorCannotLoadPlugIn = 201,
    WebKitErrorJavaUnavailable = 202,
    WebKitErrorBlockedPlugInVersion = 203
};

#ifdef __cplusplus
}
#endif
