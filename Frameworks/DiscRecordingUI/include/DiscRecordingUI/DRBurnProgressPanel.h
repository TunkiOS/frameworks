#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <DiscRecording/DiscRecording.h>
#import <AvailabilityMacros.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios) extern NSString *const DRBurnProgressPanelWillBeginNotification API_AVAILABLE(macos(10.2));
API_UNAVAILABLE(ios) extern NSString *const DRBurnProgressPanelDidFinishNotification API_AVAILABLE(macos(10.2));

API_UNAVAILABLE(ios)
@interface DRBurnProgressPanel : NSPanel {
@private
    NSTextField *_status;
    NSTextField *_taskDescription;
    NSProgressIndicator *_progress;
    NSImageView *_icon;
    NSButton *_stopButton;
    id _owner;
    DRBurn *_burnObject;
    NSSound *_successSound;
    NSSound *_failureSound;
    NSString *_description;
    BOOL _verbose;
    NSString *_curState;
}
+ (DRBurnProgressPanel *)progressPanel API_UNAVAILABLE(ios);
- (void)beginProgressSheetForBurn:(DRBurn *)burn layout:(id)layout modalForWindow:(NSWindow *)docWindow API_UNAVAILABLE(ios);
- (void)beginProgressPanelForBurn:(DRBurn *)burn layout:(id)layout API_UNAVAILABLE(ios);
- (void)setDescription:(NSString *)description API_UNAVAILABLE(ios);
- (NSString *)description API_UNAVAILABLE(ios);
- (void)setVerboseProgressStatus:(BOOL)verbose API_UNAVAILABLE(ios);
- (BOOL)verboseProgressStatus API_UNAVAILABLE(ios);
- (void)stopBurn:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
@end

@interface NSObject(DRBurnProgressPanelDelegateMethods)
- (void)burnProgressPanelWillBegin:(NSNotification *)aNotification API_UNAVAILABLE(ios);
- (void)burnProgressPanelDidFinish:(NSNotification *)aNotification API_UNAVAILABLE(ios);
- (BOOL)burnProgressPanel:(DRBurnProgressPanel *)theBurnPanel burnDidFinish:(DRBurn *)burn API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
