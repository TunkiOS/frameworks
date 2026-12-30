// A function that Core Video exports without declaring in a header, which
// SwiftUI binds. Nothing here says what it takes or returns: it only exists,
// so that what binds it loads, and stops the program when called.

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn)) static void Stop(const char *name) {
    fprintf(stderr, "CoreVideo: %s is not implemented\n", name);
    abort();
}

#define PLACEHOLDER(name) void name(void) { Stop(__func__); }

PLACEHOLDER(CVDisplayLinkSetPaused)
