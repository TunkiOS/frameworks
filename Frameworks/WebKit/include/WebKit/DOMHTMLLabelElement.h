#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMHTMLFormElement;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLLabelElement : DOMHTMLElement
@property (readonly, strong) DOMHTMLFormElement *form;
@property (copy) NSString *htmlFor;
@property (copy) NSString *accessKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
@end

#ifdef __cplusplus
}
#endif
