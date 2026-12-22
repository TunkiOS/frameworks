// Placeholder bodies for what SwiftUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SwiftUI/SwiftUI.h>
#import <SwiftUI/SwiftUI_Metal.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SwiftUI: %s is not implemented\n", name);
    abort();
}
