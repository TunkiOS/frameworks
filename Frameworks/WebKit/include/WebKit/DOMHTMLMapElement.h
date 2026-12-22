#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMHTMLCollection;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLMapElement : DOMHTMLElement
@property (readonly, strong) DOMHTMLCollection *areas;
@property (copy) NSString *name;
@end

#ifdef __cplusplus
}
#endif
