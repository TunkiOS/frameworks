#pragma once
#include <os/availability.h>
#import <WebKit/WebKitAvailability.h>
#import <objc/NSObject.h>

@class DOMEvent;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@protocol DOMEventListener <NSObject>
- (void)handleEvent:(DOMEvent *)event;
@end

#ifdef __cplusplus
}
#endif
