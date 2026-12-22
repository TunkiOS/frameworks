// Placeholder bodies for what KernelManagement declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <KernelManagement/KernelManagement.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "KernelManagement: %s is not implemented\n", name);
    abort();
}
