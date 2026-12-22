#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <DiscRecording/DiscRecording.h>
#import <AvailabilityMacros.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface DRSetupPanel : NSPanel {
@private
    NSButton *_eject;
    NSImageView *_icon;
    id _deviceChooser;
    void *_reservedSetupPanel[2];
    NSTextField *_userMessage;
    id _sp_privateStorage;
    NSButton *_ok;
    NSButton *_cancel;
}
- (id)initWithNibName:(NSString *)nibName API_UNAVAILABLE(ios);
- (NSInteger)runSetupPanel API_UNAVAILABLE(ios);
- (void)beginSetupSheetForWindow:(NSWindow *)owner modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo API_UNAVAILABLE(ios);
- (void)ok:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)cancel:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)eject:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)open:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)close:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)deviceSelectionChanged:(DRDevice *)device API_UNAVAILABLE(ios);
- (BOOL)mediaStateChanged:(NSDictionary *)status API_UNAVAILABLE(ios);
- (void)setupForDisplay API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios) extern NSString *const DRSetupPanelDeviceSelectionChangedNotification API_AVAILABLE(macos(10.2));
API_UNAVAILABLE(ios) extern NSString *const DRSetupPanelSelectedDeviceKey API_AVAILABLE(macos(10.2));

@interface NSObject(DRSetupPanelDelegate)
- (BOOL)setupPanel:(DRSetupPanel *)aPanel deviceCouldBeTarget:(DRDevice *)device API_UNAVAILABLE(ios);
- (DRDevice *)setupPanel:(DRSetupPanel *)aPanel determineBestDeviceOfA:(DRDevice *)deviceA orB:(DRDevice *)device API_UNAVAILABLE(ios);
- (void)setupPanelDeviceSelectionChanged:(NSNotification *)aNotification API_UNAVAILABLE(ios);
- (BOOL)setupPanelShouldHandleMediaReservations:(DRSetupPanel *)aPanel API_UNAVAILABLE(ios);
- (BOOL)setupPanel:(DRSetupPanel *)aPanel deviceContainsSuitableMedia:(DRDevice *)device promptString:(NSString * *)prompt API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
