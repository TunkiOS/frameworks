#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMCSSPrimitiveValue;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMRect : DOMObject
@property (readonly, strong) DOMCSSPrimitiveValue *top;
@property (readonly, strong) DOMCSSPrimitiveValue *right;
@property (readonly, strong) DOMCSSPrimitiveValue *bottom;
@property (readonly, strong) DOMCSSPrimitiveValue *left;
@end

#ifdef __cplusplus
}
#endif
