#pragma once
#include <os/availability.h>
#import <WebKit/DOMBlob.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.6, 10.14))
@interface DOMFile : DOMBlob
@property (readonly, copy) NSString *name;
@end

#ifdef __cplusplus
}
#endif
