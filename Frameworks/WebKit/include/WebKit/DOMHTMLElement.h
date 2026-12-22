#pragma once
#include <os/availability.h>
#import <WebKit/DOMElement.h>

@class DOMHTMLCollection;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLElement : DOMElement
@property (copy) NSString *title;
@property (copy) NSString *lang;
@property (copy) NSString *dir;
@property int tabIndex;
@property (copy) NSString *accessKey API_AVAILABLE(macos(10.8));
@property (copy) NSString *innerText;
@property (copy) NSString *outerText;
@property (copy) NSString *contentEditable;
@property (readonly) BOOL isContentEditable;
@property (copy) NSString *idName;
@property (readonly, strong) DOMHTMLCollection *children;
@property (readonly, copy) NSString *titleDisplayString API_AVAILABLE(macos(10.5));
- (void)click API_AVAILABLE(macos(10.8));
@end

#ifdef __cplusplus
}
#endif
