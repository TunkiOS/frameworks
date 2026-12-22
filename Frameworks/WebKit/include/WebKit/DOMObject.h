#pragma once
#include <os/availability.h>
#import <WebKit/DOMException.h>
#import <WebKit/WebScriptObject.h>

@class DOMStyleSheet;
typedef unsigned long long DOMTimeStamp;

#ifdef __cplusplus
extern "C" {
#endif

struct DOMObjectInternal;
typedef struct DOMObjectInternal DOMObjectInternal;

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMObject : WebScriptObject <NSCopying> {
@private
    DOMObjectInternal *_internal;
}
- (instancetype)init __attribute__((unavailable));
@end

@interface DOMObject(DOMLinkStyle)
@property (readonly, strong) DOMStyleSheet *sheet API_AVAILABLE(macos(10.4));
@end

#ifdef __cplusplus
}
#endif
