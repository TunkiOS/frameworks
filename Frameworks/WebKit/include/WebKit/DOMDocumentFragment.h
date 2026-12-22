#pragma once
#include <os/availability.h>
#import <WebKit/DOMNode.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMDocumentFragment : DOMNode
@end

#ifdef __cplusplus
}
#endif
