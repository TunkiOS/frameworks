#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol GKViewController
@end

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, visionos, watchos)
@interface GKDialogController : NSResponder
@property (weak, nullable) NSWindow *parentWindow API_UNAVAILABLE(watchos);
- (BOOL)presentViewController:(nonnull NSViewController<GKViewController> *)viewController API_UNAVAILABLE(watchos);
- (void)dismiss:(nonnull id)sender __attribute__((ibaction)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface GKDialogController(SharedDialogController)
+ (nonnull GKDialogController *)sharedDialogController API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
#endif
