#import <CoreGraphics/CoreGraphics.h>
#import <assert.h>
#import <dlfcn.h>
#import <math.h>

_Static_assert(sizeof(CGAffineTransform) == 6 * sizeof(CGFloat), "transform size");
_Static_assert(sizeof(CGAffineTransformComponents) == 6 * sizeof(CGFloat), "component size");
_Static_assert(__builtin_offsetof(CGAffineTransform, tx) == 4 * sizeof(CGFloat), "translation offset");

static void equal(CGFloat a, CGFloat b) { assert(fabs(a - b) < 1e-10); }
static void matrixEqual(CGAffineTransform a, CGAffineTransform b) {
    equal(a.a, b.a); equal(a.b, b.b); equal(a.c, b.c); equal(a.d, b.d); equal(a.tx, b.tx); equal(a.ty, b.ty);
}

int main(int argc, char **argv) {
    assert(argc == 2);
    void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL | RTLD_FIRST);
    assert(handle);
    CGAffineTransform (*concat)(CGAffineTransform, CGAffineTransform) = dlsym(handle, "CGAffineTransformConcat");
    CGAffineTransform (*invert)(CGAffineTransform) = dlsym(handle, "CGAffineTransformInvert");
    CGAffineTransformComponents (*decompose)(CGAffineTransform) = dlsym(handle, "CGAffineTransformDecompose");
    CGAffineTransform (*compose)(CGAffineTransformComponents) = dlsym(handle, "CGAffineTransformMakeWithComponents");
    CGRect (*bounds)(CGRect, CGAffineTransform) = dlsym(handle, "CGRectApplyAffineTransform");
    const CGAffineTransform *identity = dlsym(handle, "CGAffineTransformIdentity");
    assert(concat && invert && decompose && compose && bounds && identity);
    matrixEqual(*identity, CGAffineTransformIdentity);
    CGAffineTransform samples[] = {{1, 2, 3, 4, 5, 6}, {-2, 0, 0, 3, 0, 0}, {2, 0, 0, -3, 0, 0},
                                   {0, 0, 0, 2, 0, 0}, {0, 0, 0, 0, 0, 0}, {0, 0, 3, 4, 5, 6}, {0, 0, 0, -2, 0, 0},
                                   {5, 0.25, -0.5, 2, 8, -9}};
    for (unsigned i = 0; i < sizeof(samples)/sizeof(*samples); i++) {
        CGAffineTransform t = samples[i];
        matrixEqual(concat(t, samples[0]), CGAffineTransformConcat(t, samples[0]));
        matrixEqual(invert(t), CGAffineTransformInvert(t));
        CGAffineTransformComponents actual = decompose(t);
        CGAffineTransformComponents expected = CGAffineTransformDecompose(t);
        equal(actual.scale.width, expected.scale.width);
        equal(actual.scale.height, expected.scale.height);
        equal(actual.horizontalShear, expected.horizontalShear);
        equal(actual.rotation, expected.rotation);
        equal(actual.translation.dx, expected.translation.dx);
        equal(actual.translation.dy, expected.translation.dy);
        matrixEqual(compose(actual), CGAffineTransformMakeWithComponents(expected));
        CGRect r = CGRectMake(2, 3, -5, 7);
        CGRect a = bounds(r, t), b = CGRectApplyAffineTransform(r, t);
        equal(a.origin.x, b.origin.x); equal(a.origin.y, b.origin.y);
        equal(a.size.width, b.size.width); equal(a.size.height, b.size.height);
    }
    dlclose(handle);
}
