// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/OpenGL.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

CGLContextObj _Nullable CGLGetCurrentContext(void) { Stop(__func__); }
CGLError CGLSetCurrentContext(CGLContextObj _Nullable ctx) { Stop(__func__); }
