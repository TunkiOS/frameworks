#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLTableCellElement : DOMHTMLElement
@property (readonly) int cellIndex;
@property (copy) NSString *align;
@property (copy) NSString *axis;
@property (copy) NSString *bgColor;
@property (copy) NSString *ch;
@property (copy) NSString *chOff;
@property int colSpan;
@property int rowSpan;
@property (copy) NSString *headers;
@property (copy) NSString *height;
@property BOOL noWrap;
@property (copy) NSString *vAlign;
@property (copy) NSString *width;
@property (copy) NSString *abbr;
@property (copy) NSString *scope;
@end

#ifdef __cplusplus
}
#endif
