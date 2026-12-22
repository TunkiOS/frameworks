// Placeholder bodies for what AppleScriptKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AppleScriptKit/ASKPluginObject.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AppleScriptKit: %s is not implemented\n", name);
    abort();
}


@implementation ASKPluginObject
+ (void)pluginDidLoad:(NSBundle *)bundle { Stop(__func__); }
@end
