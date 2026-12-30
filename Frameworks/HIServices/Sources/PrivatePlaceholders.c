// Functions that HIServices exports without declaring in a header, which
// SwiftUI binds. Nothing here says what they take or return: each only
// exists, so that what binds it loads, and stops the program when called.

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn)) static void Stop(const char *name) {
    fprintf(stderr, "HIServices: %s is not implemented\n", name);
    abort();
}

#define PLACEHOLDER(name) void name(void) { Stop(__func__); }

PLACEHOLDER(_AXGetClientForCurrentRequestUntrusted)
PLACEHOLDER(_AXSetClientIdentificationOverride)
