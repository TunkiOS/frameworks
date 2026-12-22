#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMNode;
@class DOMNodeList;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLCollection : DOMObject
@property (readonly) unsigned int length;
- (DOMNode *)item:(unsigned int)index;
- (DOMNode *)namedItem:(NSString *)name;
- (DOMNodeList *)tags:(NSString *)name API_AVAILABLE(macos(10.6));
@end

#ifdef __cplusplus
}
#endif
