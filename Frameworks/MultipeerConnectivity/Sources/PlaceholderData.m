// The constants MultipeerConnectivity exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <MultipeerConnectivity/MultipeerConnectivity.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const MCErrorDomain = @"MCSession";
const NSUInteger kMCSessionMaximumNumberOfPeers = 8;
const NSUInteger kMCSessionMinimumNumberOfPeers = 2;
