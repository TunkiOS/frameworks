#import <Foundation/Foundation.h>
#include <assert.h>
#include <dlfcn.h>
#include <stdio.h>

#define CHECK(name, type, ...) do { \
    __typeof__(&name) implementation = dlsym(handle, #name); \
    assert(implementation); \
    type expected = name(__VA_ARGS__); \
    type actual = implementation(__VA_ARGS__); \
    assert(memcmp(&expected, &actual, sizeof(type)) == 0); \
} while (0)

int main(int argc, char **argv) {
    @autoreleasepool {
        assert(argc == 2);
        void *handle = dlopen(argv[1], RTLD_LOCAL | RTLD_NOW);
        assert(handle);
        NSRect a = NSMakeRect(1.2, -2.3, 3.4, 4.5);
        NSRect b = NSMakeRect(2, -1, 5, 5);
        CHECK(NSInsetRect, NSRect, a, 1, 2);
        CHECK(NSOffsetRect, NSRect, a, 3, -2);
        CHECK(NSUnionRect, NSRect, a, b);
        CHECK(NSIntersectionRect, NSRect, a, b);
        CHECK(NSIntegralRect, NSRect, a);
        CHECK(NSIntegralRectWithOptions, NSRect, a, NSAlignAllEdgesInward);
        CHECK(NSIntegralRectWithOptions, NSRect, a, NSAlignAllEdgesOutward);
        CHECK(NSIntegralRectWithOptions, NSRect, a, NSAlignAllEdgesNearest);
        CHECK(NSIntegralRectWithOptions, NSRect, a, NSAlignMinXOutward | NSAlignMinYOutward | NSAlignWidthOutward | NSAlignHeightOutward);
        CHECK(NSIsEmptyRect, BOOL, a);
        CHECK(NSPointInRect, BOOL, a.origin, a);
        CHECK(NSMouseInRect, BOOL, a.origin, a, NO);
        CHECK(NSContainsRect, BOOL, a, b);
        CHECK(NSIntersectsRect, BOOL, a, b);
        CHECK(NSEqualRects, BOOL, a, b);
        CHECK(NSEqualPoints, BOOL, a.origin, b.origin);
        CHECK(NSEqualSizes, BOOL, a.size, b.size);
        CHECK(NSEdgeInsetsEqual, BOOL, NSEdgeInsetsMake(1, 2, 3, 4), NSEdgeInsetsZero);
        CHECK(NSRectFromString, NSRect, @"foo 7 bar 9 {-2.5, 1e-3}");
        CHECK(NSPointFromString, NSPoint, @"0x10, 2");
        CHECK(NSSizeFromString, NSSize, @"before 1.2.3, 4");

        __typeof__(&NSDivideRect) divide = dlsym(handle, "NSDivideRect");
        NSRect slice, remainder, expectedSlice, expectedRemainder;
        for (NSRectEdge edge = NSRectEdgeMinX; edge <= NSRectEdgeMaxY; ++edge) {
            NSDivideRect(a, &expectedSlice, &expectedRemainder, -2, edge);
            divide(a, &slice, &remainder, -2, edge);
            assert(NSEqualRects(slice, expectedSlice) && NSEqualRects(remainder, expectedRemainder));
        }
        __typeof__(&NSStringFromRect) rectString = dlsym(handle, "NSStringFromRect");
        assert([rectString(a) isEqualToString:NSStringFromRect(a)]);
        __typeof__(&NSStringFromPoint) pointString = dlsym(handle, "NSStringFromPoint");
        assert([pointString(NSMakePoint(-0.0, 0.2)) isEqualToString:NSStringFromPoint(NSMakePoint(-0.0, 0.2))]);
        __typeof__(&NSStringFromSize) sizeString = dlsym(handle, "NSStringFromSize");
        assert([sizeString(a.size) isEqualToString:NSStringFromSize(a.size)]);
        assert(NSEqualRects(*(NSRect *)dlsym(handle, "NSZeroRect"), NSZeroRect));
        assert(NSEqualPoints(*(NSPoint *)dlsym(handle, "NSZeroPoint"), NSZeroPoint));
        assert(NSEqualSizes(*(NSSize *)dlsym(handle, "NSZeroSize"), NSZeroSize));
        assert(NSEdgeInsetsEqual(*(NSEdgeInsets *)dlsym(handle, "NSEdgeInsetsZero"), NSEdgeInsetsZero));
        puts("Foundation geometry ABI passed");
    }
    return 0;
}
