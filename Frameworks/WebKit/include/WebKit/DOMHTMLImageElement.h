#pragma once
#include <os/availability.h>
#import <WebKit/DOMHTMLElement.h>

@class NSString;
@class NSURL;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLImageElement : DOMHTMLElement
@property (copy) NSString *name;
@property (copy) NSString *align;
@property (copy) NSString *alt;
@property (copy) NSString *border;
@property int height;
@property int hspace;
@property BOOL isMap;
@property (copy) NSString *longDesc;
@property (copy) NSString *src;
@property (copy) NSString *useMap;
@property int vspace;
@property int width;
@property (readonly) BOOL complete API_AVAILABLE(macos(10.5));
@property (copy) NSString *lowsrc API_AVAILABLE(macos(10.5));
@property (readonly) int naturalHeight API_AVAILABLE(macos(10.5));
@property (readonly) int naturalWidth API_AVAILABLE(macos(10.5));
@property (readonly) int x API_AVAILABLE(macos(10.5));
@property (readonly) int y API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *altDisplayString API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSURL *absoluteImageURL API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
