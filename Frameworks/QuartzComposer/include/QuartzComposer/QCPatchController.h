#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCPatchController : NSController {
@private
    void *_QCPatchControllerPrivate;
}
@end

#ifdef __cplusplus
}
#endif
