#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A view of this framework's that a dialog can show.
API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol GKViewController
@end

/// Shows views of this framework's over a window.
API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, visionos, watchos)
@interface GKDialogController : NSResponder
/// The window it belongs to.
@property (weak, nullable) NSWindow *parentWindow API_UNAVAILABLE(watchos);
/// Shows a view, and returns whether that worked.
- (BOOL)presentViewController:(nonnull NSViewController<GKViewController> *)viewController API_UNAVAILABLE(watchos);
/// Puts the view away.
- (void)dismiss:(nonnull id)sender __attribute__((ibaction)) API_UNAVAILABLE(watchos);
@end

/// The one that all use.
API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface GKDialogController(SharedDialogController)
/// The program's controller.
+ (nonnull GKDialogController *)sharedDialogController API_UNAVAILABLE(watchos);
@end

#ifdef __cplusplus
}
#endif
#endif
