#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMFile;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.6, 10.14))
@interface DOMFileList : DOMObject
@property (readonly) unsigned int length;
- (DOMFile *)item:(unsigned int)index;
@end

#ifdef __cplusplus
}
#endif
