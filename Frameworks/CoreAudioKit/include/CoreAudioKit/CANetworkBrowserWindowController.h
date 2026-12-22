#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

@class CANetworkBrowserImpl;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11)) API_UNAVAILABLE(ios, tvos, watchos)
@interface CANetworkBrowserWindowController : NSWindowController {
@private
    CANetworkBrowserImpl *_impl;
}
+ (BOOL)isAVBSupported;
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
