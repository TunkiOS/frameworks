// Placeholder bodies for what ImageCapture declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ImageCapture/ImageCapture.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ImageCapture: %s is not implemented\n", name);
    abort();
}
