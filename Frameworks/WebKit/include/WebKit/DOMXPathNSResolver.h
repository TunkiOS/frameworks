#pragma once
#include <os/availability.h>
#import <WebKit/WebKitAvailability.h>
#import <objc/NSObject.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.5, 10.14))
@protocol DOMXPathNSResolver <NSObject>
- (NSString *)lookupNamespaceURI:(NSString *)prefix;
@end

#ifdef __cplusplus
}
#endif
