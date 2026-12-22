#pragma once
#include <os/availability.h>
#import <WebKit/DOMCSSRule.h>

@class DOMCSSStyleDeclaration;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSStyleRule : DOMCSSRule
@property (copy) NSString *selectorText;
@property (readonly, strong) DOMCSSStyleDeclaration *style;
@end

#ifdef __cplusplus
}
#endif
