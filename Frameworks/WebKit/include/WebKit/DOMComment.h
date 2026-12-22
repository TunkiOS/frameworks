#pragma once
#include <os/availability.h>
#import <WebKit/DOMCharacterData.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMComment : DOMCharacterData
@end

#ifdef __cplusplus
}
#endif
