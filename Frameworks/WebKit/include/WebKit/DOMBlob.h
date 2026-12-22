#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.6, 10.14))
@interface DOMBlob : DOMObject
@property (readonly) unsigned long long size;
@end

#ifdef __cplusplus
}
#endif
