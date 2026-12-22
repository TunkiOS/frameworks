// Placeholder bodies for what QD declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <QD/QD.h>
#import <QD/ATSUnicode.h>
#import <QD/ATSUnicodeDirectAccess.h>
#import <QD/ATSUnicodeDrawing.h>
#import <QD/ATSUnicodeFlattening.h>
#import <QD/ATSUnicodeFonts.h>
#import <QD/ATSUnicodeGlyphs.h>
#import <QD/ATSUnicodeObjects.h>
#import <QD/ATSUnicodeTypes.h>
#import <QD/ColorSyncDeprecated.h>
#import <QD/Fonts.h>
#import <QD/QDAvailability.h>
#import <QD/Quickdraw.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreServices\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "QD: %s is not implemented\n", name);
    abort();
}
