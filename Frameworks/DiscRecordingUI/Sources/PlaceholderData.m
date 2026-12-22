// The constants DiscRecordingUI exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <DiscRecordingUI/DiscRecordingUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"DiscRecording\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const DRBurnIcon = @"DRBurnIcon";
NSString *const DRBurnProgressPanelDidFinishNotification = @"DRBurnProgressPanelDidFinishNotification";
NSString *const DRBurnProgressPanelWillBeginNotification = @"DRBurnProgressPanelWillBeginNotification";
NSString *const DRBurnSetupPanelDefaultButtonDefaultTitle = @"DRBurnSetupPanelDefaultButtonDefaultTitle";
NSString *const DREraseIcon = @"DREraseIcon";
NSString *const DREraseProgressPanelDidFinishNotification = @"DREraseProgressPanelDidFinishNotification";
NSString *const DREraseProgressPanelWillBeginNotification = @"DREraseProgressPanelWillBeginNotification";
NSString *const DRSetupPanelDeviceSelectionChangedNotification = @"DRSetupPanelDeviceSelectionChangedNotification";
NSString *const DRSetupPanelSelectedDeviceKey = @"DRSetupPanelSelectedDeviceKey";
