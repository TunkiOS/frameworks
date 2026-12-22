#pragma once
#include <os/availability.h>
#import <WebKit/DOMObject.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMCounter : DOMObject
@property (readonly, copy) NSString *identifier;
@property (readonly, copy) NSString *listStyle;
@property (readonly, copy) NSString *separator;
@end

#ifdef __cplusplus
}
#endif
