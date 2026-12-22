#pragma once
#include <os/availability.h>
#import <WebKit/DOMCSSRule.h>

@class DOMCSSStyleSheet;
@class DOMMediaList;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSImportRule : DOMCSSRule
@property (readonly, copy) NSString *href;
@property (readonly, strong) DOMMediaList *media;
@property (readonly, strong) DOMCSSStyleSheet *styleSheet;
@end

#ifdef __cplusplus
}
#endif
