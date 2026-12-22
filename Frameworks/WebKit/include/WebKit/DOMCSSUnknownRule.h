#pragma once
#include <os/availability.h>
#import <WebKit/DOMCSSRule.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSUnknownRule : DOMCSSRule
@end

#ifdef __cplusplus
}
#endif
