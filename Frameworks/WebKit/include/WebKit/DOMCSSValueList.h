#pragma once
#include <os/availability.h>
#import <WebKit/DOMCSSValue.h>

@class DOMCSSValue;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCSSValueList : DOMCSSValue
@property (readonly) unsigned int length;
- (DOMCSSValue *)item:(unsigned int)index;
@end

#ifdef __cplusplus
}
#endif
