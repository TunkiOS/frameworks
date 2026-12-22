#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

@class NSViewController;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEExtensionViewController : NSViewController
@end

#ifdef __cplusplus
}
#endif
