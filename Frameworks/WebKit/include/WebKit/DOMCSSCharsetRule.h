#pragma once
#include <os/availability.h>
#import <WebKit/DOMCSSRule.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSCharsetRule : DOMCSSRule
@property (readonly, copy) NSString *encoding;
@end

#ifdef __cplusplus
}
#endif
