#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) {
    DOM_CSS_INHERIT = 0,
    DOM_CSS_PRIMITIVE_VALUE = 1,
    DOM_CSS_VALUE_LIST = 2,
    DOM_CSS_CUSTOM = 3
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSValue : DOMObject
@property (copy) NSString *cssText;
@property (readonly) unsigned short cssValueType;
@end

#ifdef __cplusplus
}
#endif
