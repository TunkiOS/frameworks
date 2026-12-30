// Functions that Core Graphics exports without declaring in a header, which
// SwiftUICore and RenderBox bind. Nothing here says what they take or return:
// each only exists, so that what binds it loads, and stops the program when
// called.

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn)) static void Stop(const char *name) {
    fprintf(stderr, "CoreGraphics: %s is not implemented\n", name);
    abort();
}

#define PLACEHOLDER(name) void name(void) { Stop(__func__); }

PLACEHOLDER(CGContextDelegateOperation)
PLACEHOLDER(CGContextGetDelegate)
PLACEHOLDER(CGContextGetGState)
PLACEHOLDER(CGContextGetRenderingState)
PLACEHOLDER(CGDataConsumerPutBytes)
PLACEHOLDER(CGImageGetHeadroom)
PLACEHOLDER(CGImageGetIdentifier)
PLACEHOLDER(CGImageGetMask)
PLACEHOLDER(CGImageGetMaskingColors)
PLACEHOLDER(CGImageGetMatte)
PLACEHOLDER(CGPathApplyWithBlock2)
PLACEHOLDER(CGPathGetNumberOfElements)
PLACEHOLDER(CGPathGetNumberOfPoints)
PLACEHOLDER(CGPathIsEllipseWithTransform)
PLACEHOLDER(CGPathIsPrimitive)
PLACEHOLDER(CGPathIsRectWithTransform)
PLACEHOLDER(CGPathIsRoundedRectWithTransform)
