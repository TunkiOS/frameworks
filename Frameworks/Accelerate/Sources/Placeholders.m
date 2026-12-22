// Placeholder bodies for what Accelerate declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <Accelerate/Accelerate.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "Accelerate: %s is not implemented\n", name);
    abort();
}
