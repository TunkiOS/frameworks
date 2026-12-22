// Placeholder bodies for what AVRouting declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <AVRouting/AVRouting.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"Network\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "AVRouting: %s is not implemented\n", name);
    abort();
}
