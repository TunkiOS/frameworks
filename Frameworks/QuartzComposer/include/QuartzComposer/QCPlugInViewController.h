#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <AppKit/AppKit.h>
#import <QuartzComposer/QCPlugIn.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCPlugInViewController : NSViewController {
@private
    void *_private;
}
- (id)initWithPlugIn:(QCPlugIn *)plugIn viewNibName:(NSString *)name;
- (QCPlugIn *)plugIn;
@end

API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCPlugIn(QCPlugInViewController)
- (QCPlugInViewController *)createViewController __attribute__((ns_returns_retained));
@end

#ifdef __cplusplus
}
#endif
