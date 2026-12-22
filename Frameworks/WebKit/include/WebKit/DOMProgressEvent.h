#pragma once
#include <os/availability.h>
#import <WebKit/DOMEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.6, 10.14))
@interface DOMProgressEvent : DOMEvent
@property (readonly) BOOL lengthComputable;
@property (readonly) unsigned long long loaded;
@property (readonly) unsigned long long total;
@end

#ifdef __cplusplus
}
#endif
