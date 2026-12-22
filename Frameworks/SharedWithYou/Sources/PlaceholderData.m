// The constants SharedWithYou exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <SharedWithYou/SharedWithYou.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"SharedWithYouCore\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

const NSPasteboardType NSPasteboardTypeCollaborationMetadata = @"com.apple.SharedWithYou.SWCollaborationMetadata";
NSString *const SWCollaborationMetadataTypeIdentifier = @"com.apple.SharedWithYou.SWCollaborationMetadata";
