#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <DiscRecording/DiscRecording.h>
#import <AvailabilityMacros.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) extern NSString *const DREraseProgressPanelWillBeginNotification API_AVAILABLE(macos(10.2));
API_UNAVAILABLE(ios) extern NSString *const DREraseProgressPanelDidFinishNotification API_AVAILABLE(macos(10.2));

API_UNAVAILABLE(ios)
@interface DREraseProgressPanel : NSPanel {
@private
    NSTextField *_taskDescription;
    NSProgressIndicator *_progress;
    NSImageView *_icon;
    id _owner;
    DRErase *_eraseObject;
    NSSound *_successSound;
    NSSound *_failureSound;
    NSString *_description;
}
+ (DREraseProgressPanel *)progressPanel API_UNAVAILABLE(ios);
- (void)beginProgressSheetForErase:(DRErase *)erase modalForWindow:(NSWindow *)docWindow API_UNAVAILABLE(ios);
- (void)beginProgressPanelForErase:(DRErase *)erase API_UNAVAILABLE(ios);
- (void)setDescription:(NSString *)description API_UNAVAILABLE(ios);
- (NSString *)description API_UNAVAILABLE(ios);
@end

@interface NSObject(DREraseProgressPanelDelegateMethods)
- (void)eraseProgressPanelWillBegin:(NSNotification *)aNotification API_UNAVAILABLE(ios);
- (void)eraseProgressPanelDidFinish:(NSNotification *)aNotification API_UNAVAILABLE(ios);
- (BOOL)eraseProgressPanel:(DREraseProgressPanel *)theErasePanel eraseDidFinish:(DRErase *)erase API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
