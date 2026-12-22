// Placeholder bodies for what SensorKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SensorKit/SensorKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"SoundAnalysis\"");
__asm__(".linker_option \"-framework\", \"Speech\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SensorKit: %s is not implemented\n", name);
    abort();
}
