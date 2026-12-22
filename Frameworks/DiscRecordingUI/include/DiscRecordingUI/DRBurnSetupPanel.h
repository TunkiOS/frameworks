#pragma once
#include <os/availability.h>
#import <DiscRecording/DiscRecording.h>
#import <DiscRecordingUI/DRSetupPanel.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface DRBurnSetupPanel : DRSetupPanel {
@private
    id _advancedItems;
    NSButton *_expander;
    NSPopUpButton *_burnSpeedPopup;
    NSButton *_appendable;
    NSMatrix *_completionActions;
    NSButton *_testBurn;
    NSButton *_verifyBurn;
    NSButton *_eraseDisc;
    void *_reservedBurnSetupPanel[4];
    void *_bsp_privateStorage;
}
+ (DRBurnSetupPanel *)setupPanel API_UNAVAILABLE(ios);
- (void)setDefaultButtonTitle:(NSString *)title API_UNAVAILABLE(ios);
- (void)setCanSelectTestBurn:(BOOL)flag API_UNAVAILABLE(ios);
- (void)setCanSelectAppendableMedia:(BOOL)flag API_UNAVAILABLE(ios);
- (DRBurn *)burnObject API_UNAVAILABLE(ios);
- (void)expand:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)burnSpeed:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)appendable:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)completionAction:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)testBurn:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)verifyBurn:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios) extern NSString *const DRBurnSetupPanelDefaultButtonDefaultTitle API_AVAILABLE(macos(10.2));

#ifdef __cplusplus
}
#endif
