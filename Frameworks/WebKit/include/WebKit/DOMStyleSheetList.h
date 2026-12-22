#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMStyleSheet;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMStyleSheetList : DOMObject
@property (readonly) unsigned int length;
- (DOMStyleSheet *)item:(unsigned int)index;
@end

#ifdef __cplusplus
}
#endif
