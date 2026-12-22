#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMCSSRule;
@class DOMCSSStyleSheet;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.4, 10.14)) {
    DOM_UNKNOWN_RULE = 0,
    DOM_STYLE_RULE = 1,
    DOM_CHARSET_RULE = 2,
    DOM_IMPORT_RULE = 3,
    DOM_MEDIA_RULE = 4,
    DOM_FONT_FACE_RULE = 5,
    DOM_PAGE_RULE = 6,
    DOM_KEYFRAMES_RULE = 7,
    DOM_KEYFRAME_RULE = 8,
    DOM_NAMESPACE_RULE = 10,
    DOM_SUPPORTS_RULE = 12,
    DOM_WEBKIT_REGION_RULE = 16,
    DOM_WEBKIT_KEYFRAMES_RULE = 7,
    DOM_WEBKIT_KEYFRAME_RULE = 8
};

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSRule : DOMObject
@property (readonly) unsigned short type;
@property (copy) NSString *cssText;
@property (readonly, strong) DOMCSSStyleSheet *parentStyleSheet;
@property (readonly, strong) DOMCSSRule *parentRule;
@end

#ifdef __cplusplus
}
#endif
