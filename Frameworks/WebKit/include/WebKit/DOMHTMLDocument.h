#pragma once
#include <os/availability.h>
#import <WebKit/DOMDocument.h>

@class DOMHTMLCollection;
@class NSString;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.14))
@interface DOMHTMLDocument : DOMDocument
@property (readonly, strong) DOMHTMLCollection *embeds API_AVAILABLE(macos(10.5));
@property (readonly, strong) DOMHTMLCollection *plugins API_AVAILABLE(macos(10.5));
@property (readonly, strong) DOMHTMLCollection *scripts API_AVAILABLE(macos(10.5));
@property (readonly) int width API_AVAILABLE(macos(10.5));
@property (readonly) int height API_AVAILABLE(macos(10.5));
@property (copy) NSString *dir API_AVAILABLE(macos(10.5));
@property (copy) NSString *designMode API_AVAILABLE(macos(10.5));
@property (readonly, copy) NSString *compatMode API_AVAILABLE(macos(10.6));
@property (copy) NSString *bgColor API_AVAILABLE(macos(10.5));
@property (copy) NSString *fgColor API_AVAILABLE(macos(10.5));
@property (copy) NSString *alinkColor API_AVAILABLE(macos(10.5));
@property (copy) NSString *linkColor API_AVAILABLE(macos(10.5));
@property (copy) NSString *vlinkColor API_AVAILABLE(macos(10.5));
- (void)open;
- (void)close;
- (void)write:(NSString *)text;
- (void)writeln:(NSString *)text;
- (void)clear API_AVAILABLE(macos(10.6));
- (void)captureEvents API_AVAILABLE(macos(10.5));
- (void)releaseEvents API_AVAILABLE(macos(10.5));
@end

#ifdef __cplusplus
}
#endif
