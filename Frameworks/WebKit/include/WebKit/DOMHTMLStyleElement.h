#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMStyleSheet;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLStyleElement : DOMHTMLElement
@property BOOL disabled;
@property (copy) NSString *media;
@property (copy) NSString *type;
@property (readonly, strong) DOMStyleSheet *sheet API_AVAILABLE(macos(10.4));
@end

#ifdef __cplusplus
}
#endif
