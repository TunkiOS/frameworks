#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLEmbedElement : DOMHTMLElement
@property (copy) NSString *align;
@property int height;
@property (copy) NSString *name;
@property (copy) NSString *src;
@property (copy) NSString *type;
@property int width;
@end

#ifdef __cplusplus
}
#endif
