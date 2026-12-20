#import <Foundation/Foundation.h>
#include <assert.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>

static NSDecimal fromString(NSString *text) {
    return [NSDecimalNumber decimalNumberWithString:text].decimalValue;
}

#define LOAD(name) __typeof__(&name) replacement##name = (__typeof__(&name))dlsym(handle, #name); assert(replacement##name)

static void check(NSDecimal actual, NSDecimal expected, NSString *operation) {
    NSString *value = NSDecimalString(&actual, nil);
    NSString *reference = NSDecimalString(&expected, nil);
    if (![value isEqualToString:reference] || actual._exponent != expected._exponent || actual._length != expected._length ||
        actual._isNegative != expected._isNegative || actual._isCompact != expected._isCompact) {
        fprintf(stderr, "%s: got %s exponent %d length %d sign %d compact %d, expected %s exponent %d length %d sign %d compact %d\n",
                operation.UTF8String, value.UTF8String, actual._exponent, actual._length, actual._isNegative, actual._isCompact,
                reference.UTF8String, expected._exponent, expected._length, expected._isNegative, expected._isCompact);
        abort();
    }
    assert(memcmp(actual._mantissa, expected._mantissa, actual._length * sizeof(unsigned short)) == 0);
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        assert(argc == 2);
        void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL | RTLD_FIRST);
        if (!handle) fprintf(stderr, "%s\n", dlerror());
        assert(handle);
        LOAD(NSDecimalCopy); LOAD(NSDecimalCompact); LOAD(NSDecimalCompare); LOAD(NSDecimalRound);
        LOAD(NSDecimalNormalize); LOAD(NSDecimalAdd); LOAD(NSDecimalSubtract); LOAD(NSDecimalMultiply); LOAD(NSDecimalDivide);
        LOAD(NSDecimalPower); LOAD(NSDecimalMultiplyByPowerOf10); LOAD(NSDecimalString);
        struct { const char *left; const char *right; } pairs[] = {
            {"1.2", "5.43"}, {"-7.5", "2.25"}, {"1", "3"}, {"1", "11"}, {"123.45", "6.7"},
            {"340282366920938463463374607431768211455", "1"}, {"7", "0"}, {"1E127", "10"},
            {"1E-128", "0.1"}, {"NaN", "1"}, {"1E-91", "1"}, {"1E-90", "1"},
            {"1234.5678", "-0.0078"}, {"12345678901234567890123456789012345678", "0.001"}
        };
        for (size_t i = 0; i < sizeof(pairs) / sizeof(*pairs); i++) {
            NSDecimal lhs = fromString(@(pairs[i].left)), rhs = fromString(@(pairs[i].right));
            assert(replacementNSDecimalCompare(&lhs, &rhs) == NSDecimalCompare(&lhs, &rhs));
            struct {
                NSCalculationError (*sdk)(NSDecimal *, const NSDecimal *, const NSDecimal *, NSRoundingMode);
                NSCalculationError (*replacement)(NSDecimal *, const NSDecimal *, const NSDecimal *, NSRoundingMode);
                const char *name;
            } operations[] = {
                {NSDecimalAdd, replacementNSDecimalAdd, "add"}, {NSDecimalSubtract, replacementNSDecimalSubtract, "subtract"},
                {NSDecimalMultiply, replacementNSDecimalMultiply, "multiply"}, {NSDecimalDivide, replacementNSDecimalDivide, "divide"}
            };
            for (size_t op = 0; op < sizeof(operations) / sizeof(*operations); op++) {
                NSDecimal expected = {0}, actual = {0};
                NSCalculationError referenceError = operations[op].sdk(&expected, &lhs, &rhs, NSRoundPlain);
                NSCalculationError error = operations[op].replacement(&actual, &lhs, &rhs, NSRoundPlain);
                NSString *label = [NSString stringWithFormat:@"%s %s %s", pairs[i].left, operations[op].name, pairs[i].right];
                if (error != referenceError) { fprintf(stderr, "%s: error %lu expected %lu\n", label.UTF8String, (unsigned long)error, (unsigned long)referenceError); abort(); }
                check(actual, expected, label);
            }
        }
        NSDecimal a = fromString(@"-1.25"), result, expected;
        for (NSRoundingMode mode = NSRoundPlain; mode <= NSRoundBankers; mode++) {
            NSDecimalRound(&expected, &a, 1, mode);
            replacementNSDecimalRound(&result, &a, 1, mode);
            check(result, expected, @"rounding");
        }
        a = fromString(@"1.2"); NSDecimal b = fromString(@"5.43"), referenceA = a, referenceB = b;
        assert(replacementNSDecimalNormalize(&a, &b, NSRoundPlain) == NSDecimalNormalize(&referenceA, &referenceB, NSRoundPlain));
        check(a, referenceA, @"normalize left"); check(b, referenceB, @"normalize right");
        assert(replacementNSDecimalPower(&result, &a, 5, NSRoundPlain) == NSDecimalPower(&expected, &a, 5, NSRoundPlain));
        check(result, expected, @"power");
        assert(replacementNSDecimalMultiplyByPowerOf10(&result, &a, -2, NSRoundPlain) == NSDecimalMultiplyByPowerOf10(&expected, &a, -2, NSRoundPlain));
        check(result, expected, @"power of ten");
        replacementNSDecimalCopy(&result, &a); assert(memcmp(&result, &a, sizeof(a)) == 0);
        expected = result; NSDecimalCompact(&expected); replacementNSDecimalCompact(&result); check(result, expected, @"compact");
        NSDictionary *locale = @{NSLocaleDecimalSeparator: @","};
        assert([replacementNSDecimalString(&a, locale) isEqualToString:NSDecimalString(&a, locale)]);
        puts("Foundation decimal arithmetic ABI passed");
    }
}
