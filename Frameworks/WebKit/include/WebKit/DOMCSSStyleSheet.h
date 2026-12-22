#pragma once
#include <os/availability.h>
#import <WebKit/DOMStyleSheet.h>

@class DOMCSSRule;
@class DOMCSSRuleList;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSStyleSheet : DOMStyleSheet
@property (readonly, strong) DOMCSSRule *ownerRule;
@property (readonly, strong) DOMCSSRuleList *cssRules;
@property (readonly, strong) DOMCSSRuleList *rules API_AVAILABLE(macos(10.6));
- (unsigned int)insertRule:(NSString *)rule index:(unsigned int)index API_AVAILABLE(macos(10.5));
- (void)deleteRule:(unsigned int)index;
- (int)addRule:(NSString *)selector style:(NSString *)style index:(unsigned int)index API_AVAILABLE(macos(10.6));
- (void)removeRule:(unsigned int)index API_AVAILABLE(macos(10.6));
@end

@interface DOMCSSStyleSheet(DOMCSSStyleSheetDeprecated)
- (unsigned int)insertRule:(NSString *)rule :(unsigned int)index API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
