#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <AppKit/NSViewController.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariExtensionViewController : NSViewController
- (void)dismissPopover API_AVAILABLE(macos(10.14.4));
@end

#endif

#ifdef __cplusplus
}
#endif
