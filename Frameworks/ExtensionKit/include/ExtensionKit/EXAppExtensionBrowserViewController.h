#pragma once
#include <os/availability.h>
#import <ExtensionFoundation/ExtensionFoundation.h>
#import <Foundation/Foundation.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(18)) API_UNAVAILABLE(watchos, tvos, visionos) __attribute__((visibility("default")))
@interface EXAppExtensionBrowserViewController : NSViewController
@end

#ifdef __cplusplus
}
#endif
