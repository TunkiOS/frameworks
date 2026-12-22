// The constants PreferencePanes exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <PreferencePanes/PreferencePanes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const _Nonnull NSPrefPaneHelpMenuAnchorKey = @"anchor";
NSString *const _Nonnull NSPrefPaneHelpMenuInfoPListKey = @"NSPrefPaneHelpAnchors";
NSString *const _Nonnull NSPrefPaneHelpMenuTitleKey = @"title";
NSString *const _Nonnull NSPreferencePaneCancelUnselectNotification = @"NSPreferencePaneCancelUnselectNotification";
NSString *const _Nonnull NSPreferencePaneDoUnselectNotification = @"NSPreferencePaneDoUnselectNotification";
NSString *const _Nonnull NSPreferencePaneSwitchToPaneNotification = @"NSPreferencePaneSwitchToPaneNotification";
NSString *const _Nonnull NSPreferencePaneUpdateHelpMenuNotification = @"NSPreferencePaneUpdateHelpMenuNotification";
NSString *const _Nonnull NSPreferencePrefPaneIsAvailableNotification = @"NSPreferencePrefPaneIsAvailableNotification";
