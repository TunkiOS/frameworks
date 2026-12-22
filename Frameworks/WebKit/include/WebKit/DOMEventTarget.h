#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <WebKit/WebKitAvailability.h>

@class DOMEvent;
@class NSString;
@protocol DOMEventListener;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@protocol DOMEventTarget <NSObject, NSCopying>
- (void)addEventListener:(NSString *)type listener:(id<DOMEventListener>)listener useCapture:(BOOL)useCapture API_AVAILABLE(macos(10.5));
- (void)removeEventListener:(NSString *)type listener:(id<DOMEventListener>)listener useCapture:(BOOL)useCapture API_AVAILABLE(macos(10.5));
- (BOOL)dispatchEvent:(DOMEvent *)event;
- (void)addEventListener:(NSString *)type :(id<DOMEventListener>)listener :(BOOL)useCapture API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
- (void)removeEventListener:(NSString *)type :(id<DOMEventListener>)listener :(BOOL)useCapture API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
