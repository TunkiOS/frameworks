#import <QuartzCore/CAMediaTimingFunction.h>
#import <objc/runtime.h>
#import <math.h>

// The standard curves are one object each. A Swift initializer cannot give another object than the one it was called on, so the
// class's own is wrapped here as the library loads.
//
// QUIRK: a function that is made by name, from control points or from an archive, also as a subclass, is the one object of a
// standard curve where each of its numbers is within a thousandth of that curve's. Any other function is an object of its own,
// and equal only to itself. Observed on macOS 27.0.1, pinned by runStackedAnimationTests.

typedef id (*Initializer)(__attribute__((ns_consumed)) id, SEL, float, float, float, float) __attribute__((ns_returns_retained));

static Initializer makeOwn;

static CAMediaTimingFunction *standardCurve(float x1, float y1, float x2, float y2) {
    static const float numbers[][4] = {{0, 0, 1, 1}, {0.42f, 0, 1, 1}, {0, 0, 0.58f, 1}, {0.42f, 0, 0.58f, 1}, {0.25f, 0.1f, 0.25f, 1}};
    enum { count = sizeof numbers / sizeof *numbers };
    static CAMediaTimingFunction *curves[count];
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        for (int i = 0; i < count; i++) {
            const float *n = numbers[i];
            curves[i] = makeOwn([CAMediaTimingFunction alloc], @selector(initWithControlPoints::::), n[0], n[1], n[2], n[3]);
        }
    });
    for (int i = 0; i < count; i++) {
        const float *n = numbers[i];
        if (fmaxf(fmaxf(fabsf(n[0] - x1), fabsf(n[1] - y1)), fmaxf(fabsf(n[2] - x2), fabsf(n[3] - y2))) < 0.001f) return curves[i];
    }
    return nil;
}

__attribute__((ns_returns_retained))
static id makeShared(__attribute__((ns_consumed)) id self, SEL selector, float x1, float y1, float x2, float y2) {
    CAMediaTimingFunction *shared = standardCurve(x1, y1, x2, y2);
    return shared ?: makeOwn(self, selector, x1, y1, x2, y2);
}

__attribute__((constructor))
static void shareStandardCurves(void) {
    Method method = class_getInstanceMethod([CAMediaTimingFunction class], @selector(initWithControlPoints::::));
    makeOwn = (Initializer)method_setImplementation(method, (IMP)makeShared);
}
