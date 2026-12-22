// Placeholder bodies for what ApplicationServices declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ApplicationServices/ApplicationServices.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"ColorSync\"");
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");
__asm__(".linker_option \"-framework\", \"CoreText\"");
__asm__(".linker_option \"-framework\", \"ImageIO\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ApplicationServices: %s is not implemented\n", name);
    abort();
}
