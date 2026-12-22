// Placeholder bodies for what MediaAccessibility declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MediaAccessibility/MediaAccessibility.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MediaAccessibility: %s is not implemented\n", name);
    abort();
}

CFArrayRef _Nonnull MAAudibleMediaCopyPreferredCharacteristics(void) { Stop(__func__); }
