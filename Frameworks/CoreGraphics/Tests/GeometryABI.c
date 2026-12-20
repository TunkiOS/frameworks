#include <CoreGraphics/CoreGraphics.h>
#include <assert.h>
#include <dlfcn.h>
#include <stdio.h>
#include <math.h>

#define LOAD(name) __typeof__(&name) local_##name = dlsym(handle, #name); assert(local_##name)
#define CHECKRECT(name, ...) do { \
    LOAD(name); \
    assert(CGRectEqualToRect(local_##name(__VA_ARGS__), name(__VA_ARGS__))); \
} while (0)
#define CHECKBOOL(name, ...) do { LOAD(name); assert(local_##name(__VA_ARGS__) == name(__VA_ARGS__)); } while (0)

int main(int argc, char **argv) {
    assert(argc == 2);
    void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
    assert(handle);
    CGRect a = CGRectMake(1, 2, 3, 4), b = CGRectMake(4, 2, 2, 3);
    CGRect negative = CGRectMake(5, 7, -4, -6);
    CHECKRECT(CGRectStandardize, negative);
    CHECKRECT(CGRectIntersection, a, b);
    CHECKRECT(CGRectUnion, a, CGRectMake(12, 20, 0, 0));
    CHECKRECT(CGRectUnion, CGRectNull, negative);
    CHECKRECT(CGRectOffset, negative, 2, 3);
    CHECKRECT(CGRectInset, a, 1.5, 2);
    CHECKRECT(CGRectInset, negative, 1, 1);
    CHECKRECT(CGRectIntegral, CGRectMake(0.2, 0.3, 0, 0));
    CHECKBOOL(CGRectContainsRect, a, CGRectNull);
    CHECKBOOL(CGRectIntersectsRect, a, b);
    CHECKBOOL(CGRectContainsPoint, a, CGPointMake(4, 6));
    CHECKBOOL(CGRectIsNull, CGRectMake(-INFINITY, 0, 0, 0));
    CHECKBOOL(CGRectIsInfinite, CGRectMake(0, 0, CGFLOAT_MAX, CGFLOAT_MAX));

    LOAD(CGRectDivide);
    for (CGRectEdge edge = CGRectMinXEdge; edge <= CGRectMaxYEdge; ++edge) {
        CGRect expectedSlice, expectedRest, slice, rest;
        CGRectDivide(a, &expectedSlice, &expectedRest, -2, edge);
        local_CGRectDivide(a, &slice, &rest, -2, edge);
        assert(CGRectEqualToRect(slice, expectedSlice));
        assert(CGRectEqualToRect(rest, expectedRest));
    }
    assert(CGRectEqualToRect(*(CGRect *)dlsym(handle, "CGRectInfinite"), CGRectInfinite));
    assert(CGRectEqualToRect(*(CGRect *)dlsym(handle, "CGRectNull"), CGRectNull));
    LOAD(CGRectCreateDictionaryRepresentation);
    LOAD(CGRectMakeWithDictionaryRepresentation);
    CFDictionaryRef representation = local_CGRectCreateDictionaryRepresentation(a);
    assert(representation);
    CFDictionaryRef expected = CGRectCreateDictionaryRepresentation(a);
    assert(CFEqual(representation, expected));
    CGRect decoded = CGRectZero;
    assert(local_CGRectMakeWithDictionaryRepresentation(representation, &decoded));
    assert(CGRectEqualToRect(decoded, a));
    CFRelease(representation);
    CFRelease(expected);
    puts("CoreGraphics geometry ABI passed");
}
