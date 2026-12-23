// The constants SafariServices exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#include <TargetConditionals.h>
#if TARGET_OS_OSX
#import <SafariServices/SafariServices.h>
#import <SafariServices/SFContentBlockerManager.h>
#import <SafariServices/SFContentBlockerState.h>
#import <SafariServices/SFError.h>
#import <SafariServices/SFFoundation.h>
#import <SafariServices/SFSafariApplication.h>
#import <SafariServices/SFSafariExtension.h>
#import <SafariServices/SFSafariExtensionHandler.h>
#import <SafariServices/SFSafariExtensionHandling.h>
#import <SafariServices/SFSafariExtensionManager.h>
#import <SafariServices/SFSafariExtensionState.h>
#import <SafariServices/SFSafariExtensionViewController.h>
#import <SafariServices/SFSafariPage.h>
#import <SafariServices/SFSafariPageProperties.h>
#import <SafariServices/SFSafariSettings.h>
#import <SafariServices/SFSafariTab.h>
#import <SafariServices/SFSafariToolbarItem.h>
#import <SafariServices/SFSafariWindow.h>
#import <SafariServices/SFSwiftOverlaySupport.h>
#import <SafariServices/SFUniversalLink.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const SFExtensionMessageKey = @"message";
NSString *const SFExtensionProfileKey = @"profile";
NSString *const SFSafariSettingsErrorDomain = @"com.apple.SafariServices.SFSafariSettingsError";
void *_SFSafariServicesAvailable;
SFSafariServicesVersion _SFSafariServicesVersion = 6;
#endif
