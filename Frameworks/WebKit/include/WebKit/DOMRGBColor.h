#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMCSSPrimitiveValue;
@class NSColor;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMRGBColor : DOMObject
@property (readonly, strong) DOMCSSPrimitiveValue *red;
@property (readonly, strong) DOMCSSPrimitiveValue *green;
@property (readonly, strong) DOMCSSPrimitiveValue *blue;
@property (readonly, strong) DOMCSSPrimitiveValue *alpha;
@property (readonly, copy) NSColor *color API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
