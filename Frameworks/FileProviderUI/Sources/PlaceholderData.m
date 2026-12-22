// The constants FileProviderUI exports, with the values the installed library holds.
// Written by Scripts/scaffold-framework.py.
#import <FileProviderUI/FileProviderUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"FileProvider\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

NSString *const FPUIErrorDomain = @"com.apple.FileProviderUI";
