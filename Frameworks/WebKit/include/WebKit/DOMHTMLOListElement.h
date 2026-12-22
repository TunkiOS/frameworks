#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLOListElement : DOMHTMLElement
@property BOOL compact;
@property int start;
@property (copy) NSString *type;
@end

#ifdef __cplusplus
}
#endif
