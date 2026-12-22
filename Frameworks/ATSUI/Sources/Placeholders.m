// Placeholder bodies for what ATSUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ATSUI/ATSAvailability.h>
#import <ATSUI/ATSUnicode.h>
#import <ATSUI/ATSUnicodeDirectAccess.h>
#import <ATSUI/ATSUnicodeDrawing.h>
#import <ATSUI/ATSUnicodeFlattening.h>
#import <ATSUI/ATSUnicodeFonts.h>
#import <ATSUI/ATSUnicodeGlyphs.h>
#import <ATSUI/ATSUnicodeObjects.h>
#import <ATSUI/ATSUnicodeTypes.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ATSUI: %s is not implemented\n", name);
    abort();
}
