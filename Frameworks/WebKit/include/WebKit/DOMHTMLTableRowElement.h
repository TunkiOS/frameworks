#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMHTMLCollection;
@class DOMHTMLElement;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLTableRowElement : DOMHTMLElement
@property (readonly) int rowIndex;
@property (readonly) int sectionRowIndex;
@property (readonly, strong) DOMHTMLCollection *cells;
@property (copy) NSString *align;
@property (copy) NSString *bgColor;
@property (copy) NSString *ch;
@property (copy) NSString *chOff;
@property (copy) NSString *vAlign;
- (DOMHTMLElement *)insertCell:(int)index;
- (void)deleteCell:(int)index;
@end

#ifdef __cplusplus
}
#endif
