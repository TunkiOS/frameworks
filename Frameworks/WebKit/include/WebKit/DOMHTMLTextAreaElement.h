#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMHTMLFormElement;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLTextAreaElement : DOMHTMLElement
@property BOOL autofocus API_AVAILABLE(macos(10.6));
@property BOOL disabled;
@property (readonly, strong) DOMHTMLFormElement *form;
@property (copy) NSString *name;
@property BOOL readOnly;
@property int rows;
@property int cols;
@property (readonly, copy) NSString *type;
@property (copy) NSString *defaultValue;
@property (copy) NSString *value;
@property (readonly) BOOL willValidate API_AVAILABLE(macos(10.6));
@property int selectionStart API_AVAILABLE(macos(10.5));
@property int selectionEnd API_AVAILABLE(macos(10.5));
@property (copy) NSString *accessKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
- (void)select;
- (void)setSelectionRange:(int)start end:(int)end API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
