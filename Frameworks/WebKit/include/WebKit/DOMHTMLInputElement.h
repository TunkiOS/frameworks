#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMFileList;
@class DOMHTMLFormElement;
@class NSString;
@class NSURL;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLInputElement : DOMHTMLElement
@property (copy) NSString *accept;
@property (copy) NSString *alt;
@property BOOL autofocus API_AVAILABLE(macos(10.6));
@property BOOL defaultChecked;
@property BOOL checked;
@property BOOL disabled;
@property (readonly, strong) DOMHTMLFormElement *form;
@property (strong) DOMFileList *files API_AVAILABLE(macos(10.6));
@property BOOL indeterminate API_AVAILABLE(macos(10.5));
@property int maxLength;
@property BOOL multiple API_AVAILABLE(macos(10.6));
@property (copy) NSString *name;
@property BOOL readOnly;
@property (copy) NSString *size;
@property (copy) NSString *src;
@property (copy) NSString *type;
@property (copy) NSString *defaultValue;
@property (copy) NSString *value;
@property (readonly) BOOL willValidate API_AVAILABLE(macos(10.6));
@property int selectionStart API_AVAILABLE(macos(10.5));
@property int selectionEnd API_AVAILABLE(macos(10.5));
@property (copy) NSString *align;
@property (copy) NSString *useMap;
@property (copy) NSString *accessKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
@property (readonly, copy) NSString *altDisplayString API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSURL *absoluteImageURL API_AVAILABLE(macos(10.5));
- (void)select;
- (void)setSelectionRange:(int)start end:(int)end API_AVAILABLE(macos(10.5));
- (void)click;
@end

#ifdef __cplusplus
}
#endif
