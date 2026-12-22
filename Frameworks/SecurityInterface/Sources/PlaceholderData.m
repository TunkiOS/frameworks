// The constants SecurityInterface exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <SecurityInterface/SecurityInterface.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Security\"");
__asm__(".linker_option \"-framework\", \"SecurityFoundation\"");

NSString *const SFAuthorizationPluginViewUserNameKey = @"UserName";
NSString *const SFAuthorizationPluginViewUserShortNameKey = @"UserShortName";
NSString *SFCertificateViewDisclosureStateDidChange = @"SFCertificateViewDisclosureStateDidChange";
NSString *const SFDisplayViewException = @"Mechanism Invoke Error";
