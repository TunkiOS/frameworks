#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMHTMLFormElement;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLFieldSetElement : DOMHTMLElement
@property (readonly, strong) DOMHTMLFormElement *form;
@end

#ifdef __cplusplus
}
#endif
