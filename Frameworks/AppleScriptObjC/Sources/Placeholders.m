// Placeholder bodies for what AppleScriptObjC declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AppleScriptObjC/AppleScriptObjC.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AppleScriptObjC: %s is not implemented\n", name);
    abort();
}


@implementation NSBundle (AppleScriptObjCPlaceholders)
- (void)loadAppleScriptObjectiveCScripts { Stop(__func__); }
@end
