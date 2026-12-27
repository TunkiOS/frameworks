// Conversions between user and device space, with what macOS 27.0.1's Core Graphics gives for them. Runs against
// the library named, or the system's.
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>

static void *handle;
static int failures;
#define CALL(name) ((__typeof__(&name))dlsym(handle, #name))

static void check(const char *what, const char *of, const CGFloat *found, const double *expected, int count) {
    for (int i = 0; i < count; ++i)
        if (!(found[i] == expected[i] || fabs(found[i] - expected[i]) < 1e-4)) {
            printf("FAIL %s, %s [%d]: %g, not %g\n", what, of, i, found[i], expected[i]);
            failures++;
        }
}

struct expected { double transform[6], points[4], sizes[4], toDevice[4], toUser[4], negative[4]; };

static void run(const char *what, CGContextRef c, struct expected e) {
    CGAffineTransform t = CALL(CGContextGetUserSpaceToDeviceSpaceTransform)(c);
    check(what, "transform", (CGFloat *)&t, e.transform, 6);
    CGPoint points[] = {CALL(CGContextConvertPointToDeviceSpace)(c, CGPointMake(3, 4)),
                        CALL(CGContextConvertPointToUserSpace)(c, CGPointMake(3, 4))};
    check(what, "points", (CGFloat *)points, e.points, 4);
    CGSize sizes[] = {CALL(CGContextConvertSizeToDeviceSpace)(c, CGSizeMake(3, 4)),
                      CALL(CGContextConvertSizeToUserSpace)(c, CGSizeMake(3, 4))};
    check(what, "sizes", (CGFloat *)sizes, e.sizes, 4);
    CGRect rect = CALL(CGContextConvertRectToDeviceSpace)(c, CGRectMake(1, 2, 3, 4));
    check(what, "rectangle to device", (CGFloat *)&rect, e.toDevice, 4);
    rect = CALL(CGContextConvertRectToUserSpace)(c, CGRectMake(1, 2, 3, 4));
    check(what, "rectangle to user", (CGFloat *)&rect, e.toUser, 4);
    rect = CALL(CGContextConvertRectToDeviceSpace)(c, CGRectMake(4, 6, -3, -4));
    check(what, "rectangle of negative size", (CGFloat *)&rect, e.negative, 4);
    rect = CALL(CGContextConvertRectToDeviceSpace)(c, CGRectNull);
    check(what, "null rectangle", (CGFloat *)&rect, (double[]){INFINITY, INFINITY, 0, 0}, 4);
}

int main(int argc, char **argv) {
    handle = argc > 1 ? dlopen(argv[1], RTLD_LOCAL | RTLD_NOW) : RTLD_DEFAULT;
    if (!handle) { puts(dlerror()); return 1; }
    CGColorSpaceRef color = CALL(CGColorSpaceCreateDeviceRGB)();
    CGContextRef c = CALL(CGBitmapContextCreate)(NULL, 20, 30, 8, 0, color, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
    if (!c) { puts("no context"); return 1; }
    run("fresh", c, (struct expected){{1, 0, 0, -1, 0, 30}, {3, 26, 3, 26}, {3, -4, 3, -4}, {1, 24, 3, 4}, {1, 24, 3, 4}, {1, 24, 3, 4}});
    CALL(CGContextSaveGState)(c);
    CALL(CGContextTranslateCTM)(c, 5, 6);
    CALL(CGContextScaleCTM)(c, 2, -3);
    run("scaled", c, (struct expected){{2, 0, 0, 3, 5, 24}, {11, 36, -1, -6.666667}, {6, 12, 1.5, 1.333333},
                                       {7, 30, 6, 12}, {-2, -7.333333, 1.5, 1.333333}, {7, 30, 6, 12}});
    CALL(CGContextRotateCTM)(c, M_PI / 6);
    run("rotated", c, (struct expected){{1.732051, 1.5, -1, 2.598076, 5, 24}, {6.196152, 38.892305, -4.199359, -5.273503},
                                        {1.196152, 14.892305, 1.965705, 0.404701}, {0.732051, 30.696152, 9.196152, 14.892305},
                                        {-5.398717, -6.100847, 1.965705, 1.904701}, {0.732051, 30.696152, 9.196152, 14.892305}});
    CALL(CGContextRestoreGState)(c);
    CALL(CGContextScaleCTM)(c, 0, 1);
    run("flat", c, (struct expected){{0, 0, 0, -1, 0, 30}, {0, 26, 3, 4}, {0, -4, 0, -4}, {0, 24, 0, 4}, {1, 2, 3, 4}, {0, 24, 0, 4}});
    run("no context", NULL, (struct expected){{1, 0, 0, 1, 0, 0}, {3, 4, 3, 4}, {3, 4, 3, 4}, {1, 2, 3, 4}, {1, 2, 3, 4}, {4, 6, -3, -4}});
    CALL(CGContextRelease)(c);
    CALL(CGColorSpaceRelease)(color);
    puts(failures ? "FAILED" : "CoreGraphics device space passed");
    return failures != 0;
}
