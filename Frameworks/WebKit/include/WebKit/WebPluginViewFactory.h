#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *WebPlugInBaseURLKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebPlugInAttributesKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebPlugInContainerKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebPlugInContainingElementKey API_DEPRECATED("No longer supported.", macos(10.3, 10.14));
extern NSString *WebPlugInShouldLoadMainResourceKey API_DEPRECATED("No longer supported.", macos(10.6, 10.14));

API_DEPRECATED("No longer supported.", macos(10.3, 10.14))
@protocol WebPlugInViewFactory <NSObject>
+ (NSView *)plugInViewWithArguments:(NSDictionary *)arguments;
@end

#ifdef __cplusplus
}
#endif
