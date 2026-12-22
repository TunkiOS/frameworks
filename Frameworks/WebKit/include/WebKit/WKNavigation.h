#pragma once
#include <os/availability.h>
#import <WebKit/WKFoundation.h>
#import <Foundation/Foundation.h>
#import <WebKit/WKWebpagePreferences.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_attr("@MainActor"))) __attribute__((visibility("default"))) API_AVAILABLE(macos(10.10), ios(8.0))
@interface WKNavigation : NSObject
@property (readonly, nonatomic) WKContentMode effectiveContentMode API_AVAILABLE(ios(13.0));
@end

#ifdef __cplusplus
}
#endif
