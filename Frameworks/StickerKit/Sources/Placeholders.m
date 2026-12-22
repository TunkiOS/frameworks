// Placeholder bodies for what StickerKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <StickerKit/StickerKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"OSLog\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "StickerKit: %s is not implemented\n", name);
    abort();
}
