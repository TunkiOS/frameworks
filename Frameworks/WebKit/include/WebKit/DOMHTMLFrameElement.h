#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class DOMAbstractView;
@class DOMDocument;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLFrameElement : DOMHTMLElement
@property (copy) NSString *frameBorder;
@property (copy) NSString *longDesc;
@property (copy) NSString *marginHeight;
@property (copy) NSString *marginWidth;
@property (copy) NSString *name;
@property BOOL noResize;
@property (copy) NSString *scrolling;
@property (copy) NSString *src;
@property (readonly, strong) DOMDocument *contentDocument;
@property (readonly, strong) DOMAbstractView *contentWindow API_AVAILABLE(macos(10.5));
@property (copy) NSString *location API_AVAILABLE(macos(10.5));
@property (readonly) int width API_AVAILABLE(macos(10.5));
@property (readonly) int height API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
