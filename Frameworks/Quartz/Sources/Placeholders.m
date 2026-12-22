// Placeholder bodies for what Quartz declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Quartz/Quartz.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"PDFKit\"");
__asm__(".linker_option \"-framework\", \"QuartzCore\"");
__asm__(".linker_option \"-framework\", \"QuickLookUI\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Quartz: %s is not implemented\n", name);
    abort();
}
