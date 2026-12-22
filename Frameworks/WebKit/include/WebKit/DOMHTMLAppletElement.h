#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLAppletElement : DOMHTMLElement
@property (copy) NSString *align;
@property (copy) NSString *alt;
@property (copy) NSString *archive;
@property (copy) NSString *code;
@property (copy) NSString *codeBase;
@property (copy) NSString *height;
@property int hspace;
@property (copy) NSString *name;
@property (copy) NSString *object;
@property int vspace;
@property (copy) NSString *width;
@end

#ifdef __cplusplus
}
#endif
