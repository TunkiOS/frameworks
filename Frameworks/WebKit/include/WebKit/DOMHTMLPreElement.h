#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLPreElement : DOMHTMLElement
@property int width;
@property BOOL wrap API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
