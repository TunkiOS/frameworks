// Placeholder bodies for what SwiftUICore declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SwiftUICore/SwiftUICore.h>
#import <SwiftUICore/SwiftUI_Metal.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreText\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SwiftUICore: %s is not implemented\n", name);
    abort();
}
