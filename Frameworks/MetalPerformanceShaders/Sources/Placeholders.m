// Placeholder bodies for what MetalPerformanceShaders declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MetalPerformanceShaders/MetalPerformanceShaders.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MetalPerformanceShaders: %s is not implemented\n", name);
    abort();
}

id<MTLDevice> _Nullable MPSGetPreferredDevice(MPSDeviceOptions options) { Stop(__func__); }
void MPSHintTemporaryMemoryHighWaterMark(id<MTLCommandBuffer> _Nonnull cmdBuf, NSUInteger bytes) { Stop(__func__); }
void MPSSetHeapCacheDuration(id<MTLCommandBuffer> _Nonnull cmdBuf, double seconds) { Stop(__func__); }
BOOL MPSSupportsMTLDevice(id<MTLDevice> _Nullable device) { Stop(__func__); }
