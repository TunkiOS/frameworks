#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class NSString;
@class NSURL;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLAnchorElement : DOMHTMLElement
@property (copy) NSString *charset;
@property (copy) NSString *coords;
@property (copy) NSString *hreflang;
@property (copy) NSString *name;
@property (copy) NSString *rel;
@property (copy) NSString *rev;
@property (copy) NSString *shape;
@property (copy) NSString *target;
@property (copy) NSString *type;
@property (copy) NSString *accessKey API_DEPRECATED("No longer supported.", macos(10.4, 10.8));
@property (readonly, copy) NSString *text API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSURL *absoluteLinkURL API_AVAILABLE(macos(10.5));
@property (copy) NSString *href;
@property (readonly, copy) NSString *protocol API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *host API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *hostname API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *port API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *pathname API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *search API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *hashName API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
