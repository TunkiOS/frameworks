#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMHTMLFormElement;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLButtonElement : DOMHTMLElement
@property BOOL autofocus API_AVAILABLE(macos(10.6));
@property BOOL disabled;
@property (readonly, strong) DOMHTMLFormElement *form;
@property (copy) NSString *type;
@property (copy) NSString *name;
@property (copy) NSString *value;
@property (readonly) BOOL willValidate API_AVAILABLE(macos(10.6));
@property (copy) NSString *accessKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
- (void)click API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
