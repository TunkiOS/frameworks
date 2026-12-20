#import <Foundation/Foundation.h>
#import <assert.h>
#import <dlfcn.h>

int main(int argc, char **argv) {
    @autoreleasepool {
        assert(argc == 2);
        // Load the range implementation with NSString supplied by the host.
        void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL | RTLD_FIRST);
        assert(handle);
        NSString *(*format)(NSRange) = dlsym(handle, "NSStringFromRange");
        NSRange (*parse)(NSString *) = dlsym(handle, "NSRangeFromString");
        assert(format && parse);
        assert([format(NSMakeRange(3, 5)) isEqualToString:@"{3, 5}"]);
        assert(NSEqualRanges(parse(@"foo 7 bar 9"), NSMakeRange(7, 9)));
        assert(NSEqualRanges(parse(@"-12, -3"), NSMakeRange(12, 3)));
        assert(NSEqualRanges(parse(@"123"), NSMakeRange(123, 0)));
        assert(NSEqualRanges(parse(@"no range"), NSMakeRange(0, 0)));
        for (NSString *input in @[@"{3, 5}", @"foo 7 bar 9", @"-12, -3",
                                  @"123", @"no range", @"١٢, ٣", @"x1٢3, 4", @"010, 0x10",
                                  @"09, 010", @"18446744073709551616, 2"]) {
            assert(NSEqualRanges(parse(input), NSRangeFromString(input)));
        }
        dlclose(handle);
    }
}
