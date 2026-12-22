#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMStyleSheet;
@class NSString;
@class NSURL;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLLinkElement : DOMHTMLElement
@property BOOL disabled;
@property (copy) NSString *charset;
@property (copy) NSString *href;
@property (copy) NSString *hreflang;
@property (copy) NSString *media;
@property (copy) NSString *rel;
@property (copy) NSString *rev;
@property (copy) NSString *target;
@property (copy) NSString *type;
@property (readonly, strong) DOMStyleSheet *sheet API_AVAILABLE(macos(10.4));
@property (readonly, copy) NSURL *absoluteLinkURL API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
