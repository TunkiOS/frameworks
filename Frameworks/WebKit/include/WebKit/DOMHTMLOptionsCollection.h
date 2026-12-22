#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMHTMLOptionElement;
@class DOMNode;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLOptionsCollection : DOMObject
@property int selectedIndex API_AVAILABLE(macos(10.5));
@property unsigned int length;
- (DOMNode *)namedItem:(NSString *)name;
- (void)add:(DOMHTMLOptionElement *)option index:(unsigned int)index API_AVAILABLE(macos(10.5));
- (void)remove:(unsigned int)index API_AVAILABLE(macos(10.6));
- (DOMNode *)item:(unsigned int)index;
@end

#ifdef __cplusplus
}
#endif
