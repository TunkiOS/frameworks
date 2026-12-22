#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMHTMLElement;
@class DOMHTMLFormElement;
@class DOMHTMLOptionsCollection;
@class DOMNode;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLSelectElement : DOMHTMLElement
@property BOOL autofocus API_AVAILABLE(macos(10.6));
@property BOOL disabled;
@property (readonly, strong) DOMHTMLFormElement *form;
@property BOOL multiple;
@property (copy) NSString *name;
@property int size;
@property (readonly, copy) NSString *type;
@property (readonly, strong) DOMHTMLOptionsCollection *options;
@property (readonly) int length;
@property int selectedIndex;
@property (copy) NSString *value;
@property (readonly) BOOL willValidate API_AVAILABLE(macos(10.6));
- (DOMNode *)item:(unsigned int)index API_AVAILABLE(macos(10.6));
- (DOMNode *)namedItem:(NSString *)name API_AVAILABLE(macos(10.6));
- (void)add:(DOMHTMLElement *)element before:(DOMHTMLElement *)before API_AVAILABLE(macos(10.5));
- (void)remove:(int)index;
@end

@interface DOMHTMLSelectElement(DOMHTMLSelectElementDeprecated)
- (void)add:(DOMHTMLElement *)element :(DOMHTMLElement *)before API_DEPRECATED("No longer supported.", macos(10.4, 10.5));
@end

#ifdef __cplusplus
}
#endif
