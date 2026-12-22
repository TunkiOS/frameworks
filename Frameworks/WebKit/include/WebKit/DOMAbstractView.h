#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class DOMDocument;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMAbstractView : DOMObject
@property (readonly, strong) DOMDocument *document;
@end

#ifdef __cplusplus
}
#endif
