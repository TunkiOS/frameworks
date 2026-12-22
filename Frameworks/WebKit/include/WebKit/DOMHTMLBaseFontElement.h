#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLBaseFontElement : DOMHTMLElement
@property (copy) NSString *color;
@property (copy) NSString *face;
@property (copy) NSString *size;
@end

#ifdef __cplusplus
}
#endif
