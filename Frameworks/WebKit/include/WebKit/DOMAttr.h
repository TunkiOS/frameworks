#pragma once
#include <os/availability.h>
#import <WebKit/DOMNode.h>

@class DOMCSSStyleDeclaration;
@class DOMElement;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMAttr : DOMNode
@property (readonly, copy) NSString *name;
@property (readonly) BOOL specified;
@property (copy) NSString *value;
@property (readonly, strong) DOMElement *ownerElement;
@property (readonly, strong) DOMCSSStyleDeclaration *style API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
