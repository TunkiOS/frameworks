// Placeholder bodies for what ImagePlayground declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ImagePlayground/ImagePlayground.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ImagePlayground: %s is not implemented\n", name);
    abort();
}
