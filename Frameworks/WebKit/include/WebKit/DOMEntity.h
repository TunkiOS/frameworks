#pragma once
#include <os/availability.h>
#import <WebKit/DOMNode.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMEntity : DOMNode
@property (readonly, copy) NSString *publicId;
@property (readonly, copy) NSString *systemId;
@property (readonly, copy) NSString *notationName;
@end

#ifdef __cplusplus
}
#endif
