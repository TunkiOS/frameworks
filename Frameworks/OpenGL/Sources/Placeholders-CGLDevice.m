// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/OpenGL.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

cl_device_id _Nonnull CGLGetDeviceFromGLRenderer(GLint rendererID) { Stop(__func__); }
CGLShareGroupObj _Nullable CGLGetShareGroup(CGLContextObj _Nonnull ctx) { Stop(__func__); }
