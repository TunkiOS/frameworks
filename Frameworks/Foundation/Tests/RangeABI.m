#import <Foundation/NSRange.h>
#import <assert.h>
#import <dlfcn.h>
#import <string.h>

_Static_assert(sizeof(NSRange) == 2 * sizeof(NSUInteger), "NSRange size");
_Static_assert(__builtin_offsetof(NSRange, location) == 0, "NSRange location");
_Static_assert(__builtin_offsetof(NSRange, length) == sizeof(NSUInteger), "NSRange length");

int main(void) {
    // Exercise the two range exports in the replacement rather than in
    // Foundation loaded from the operating system.
    Dl_info info;
    assert(dladdr((const void *)NSUnionRange, &info) != 0);
    assert(strstr(info.dli_fname, ".build/foundation-range-tests/Foundation.framework/"));
    assert(dladdr((const void *)NSIntersectionRange, &info) != 0);
    assert(strstr(info.dli_fname, ".build/foundation-range-tests/Foundation.framework/"));

    NSRange range = NSMakeRange(2, 5);
    assert(NSEqualRanges(NSUnionRange(range, NSMakeRange(4, 5)), NSMakeRange(2, 7)));
    assert(NSEqualRanges(NSIntersectionRange(range, NSMakeRange(4, 5)), NSMakeRange(4, 3)));
    assert(NSEqualRanges(NSIntersectionRange(range, NSMakeRange(7, 1)), NSMakeRange(0, 0)));
    return 0;
}
