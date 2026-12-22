#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLParamElement : DOMHTMLElement
@property (copy) NSString *name;
@property (copy) NSString *type;
@property (copy) NSString *value;
@property (copy) NSString *valueType;
@end

#ifdef __cplusplus
}
#endif
