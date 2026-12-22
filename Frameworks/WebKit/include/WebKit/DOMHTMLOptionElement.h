#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMHTMLFormElement;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLOptionElement : DOMHTMLElement
@property BOOL disabled;
@property (readonly, strong) DOMHTMLFormElement *form;
@property (copy) NSString *label;
@property BOOL defaultSelected;
@property BOOL selected;
@property (copy) NSString *value;
@property (readonly, copy) NSString *text;
@property (readonly) int index;
@end

#ifdef __cplusplus
}
#endif
