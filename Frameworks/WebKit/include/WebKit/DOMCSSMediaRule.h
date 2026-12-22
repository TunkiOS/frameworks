#pragma once
#include <os/availability.h>
#import <WebKit/DOMCSSRule.h>

@class DOMCSSRuleList;
@class DOMMediaList;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSMediaRule : DOMCSSRule
@property (readonly, strong) DOMMediaList *media;
@property (readonly, strong) DOMCSSRuleList *cssRules;
- (unsigned int)insertRule:(NSString *)rule index:(unsigned int)index API_AVAILABLE(macos(10.5));
- (void)deleteRule:(unsigned int)index;
@end

@interface DOMCSSMediaRule(DOMCSSMediaRuleDeprecated)
- (unsigned int)insertRule:(NSString *)rule :(unsigned int)index API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
