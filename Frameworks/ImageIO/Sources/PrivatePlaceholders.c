// What ImageIO exports without declaring in a header, which SwiftUICore
// binds. Nothing here says what the functions take or return: each only
// exists, so that what binds it loads, and stops the program when called.
// The option key holds its own name, not the value the system's has.

#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn)) static void Stop(const char *name) {
    fprintf(stderr, "ImageIO: %s is not implemented\n", name);
    abort();
}

#define PLACEHOLDER(name) void name(void) { Stop(__func__); }

PLACEHOLDER(CGImageCopySourceData)
PLACEHOLDER(CGImageCreateByMatchingToColorSpace)

const CFStringRef kCGImageSourceFailForDataNotMatchingHint = CFSTR("kCGImageSourceFailForDataNotMatchingHint");
