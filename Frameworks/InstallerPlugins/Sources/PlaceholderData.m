// The constants InstallerPlugins exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <InstallerPlugins/InstallerPlugins.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const InstallerState_Choice_CustomLocation = @"Choice_Custom_Location";
NSString *const InstallerState_Choice_Identifier = @"Choice_Identifier";
NSString *const InstallerState_Choice_Installed = @"Choice_Installed";
