#import <Foundation/Foundation.h>
#include <assert.h>
#include <dlfcn.h>
#include <math.h>
#include <limits.h>

static void verify(Class numberClass) {
    NSNumber *small = [numberClass numberWithChar:-7];
    assert(small.charValue == -7 && small.intValue == -7 && small.longLongValue == -7);
    assert(small.unsignedCharValue == (unsigned char)-7);
    assert(strcmp(small.objCType, "c") == 0);
    char smallBytes = 0;
    [small getValue:&smallBytes size:sizeof(smallBytes)];
    assert(smallBytes == -7);
    NSNumber *byte = [numberClass numberWithUnsignedChar:255];
    assert(byte.unsignedCharValue == 255 && byte.intValue == 255);
    assert(strcmp(byte.objCType, "s") == 0);
    NSNumber *ushort = [[numberClass alloc] initWithUnsignedShort:65535];
    assert(ushort.unsignedShortValue == 65535 && ushort.intValue == 65535);
    assert(strcmp(ushort.objCType, "i") == 0);
    NSNumber *uint = [numberClass numberWithUnsignedInt:UINT_MAX];
    assert(uint.unsignedIntValue == UINT_MAX && uint.longLongValue == UINT_MAX);
    NSNumber *large = [numberClass numberWithUnsignedLongLong:ULLONG_MAX];
    assert(large.unsignedLongLongValue == ULLONG_MAX && large.longLongValue == -1);
    assert(large.doubleValue > (double)LLONG_MAX);
    assert([large.stringValue isEqualToString:@"18446744073709551615"]);
    assert([large compare:small] == NSOrderedDescending);
    NSDecimal exact = large.decimalValue;
    assert([NSDecimalString(&exact, nil) isEqualToString:@"18446744073709551615"]);

    NSNumber *floating = [numberClass numberWithFloat:0.1f];
    assert(strcmp(floating.objCType, "f") == 0 && floating.floatValue == 0.1f);
    float floatBytes = 0;
    [floating getValue:&floatBytes size:sizeof(floatBytes)];
    assert(floatBytes == 0.1f && [floating.stringValue isEqualToString:@"0.1"]);
    NSNumber *fraction = [[numberClass alloc] initWithDouble:-1.5];
    assert(fraction.longLongValue == -1 && fraction.doubleValue == -1.5);
    assert([fraction.stringValue isEqualToString:@"-1.5"]);
    NSDecimal decimal = fraction.decimalValue;
    assert([NSDecimalString(&decimal, nil) isEqualToString:@"-1.5"]);
    assert([[fraction descriptionWithLocale:[NSLocale localeWithLocaleIdentifier:@"de_DE"]] isEqualToString:@"-1,5"]);
    NSNumber *integer = [numberClass numberWithInt:1];
    NSNumber *doubleOne = [numberClass numberWithDouble:1.0];
    NSNumber *boolean = [numberClass numberWithBool:YES];
    assert(boolean.boolValue && [integer isEqualToNumber:doubleOne]);
    assert([boolean compare:integer] == NSOrderedSame && integer.hash == boolean.hash);
    assert(![[numberClass numberWithBool:NO] boolValue]);
    assert([integer copy] == integer);
    NSNumber *notANumber = [numberClass numberWithDouble:NAN];
    assert(isnan(notANumber.doubleValue) && notANumber.longLongValue == 0);
    NSDecimal invalid = notANumber.decimalValue;
    assert(NSDecimalIsNotANumber(&invalid));
    assert([notANumber compare:integer] == NSOrderedAscending);
    assert([notANumber compare:small] == NSOrderedDescending);
    assert([integer compare:notANumber] == NSOrderedDescending);
    assert([notANumber compare:[numberClass numberWithDouble:NAN]] == NSOrderedSame);
    assert([numberClass numberWithDouble:INFINITY].longLongValue == LLONG_MAX);
    assert([numberClass numberWithDouble:-INFINITY].longLongValue == LLONG_MIN);
}

int main(int argc, char **argv) {
    @autoreleasepool {
        verify(NSNumber.class);
        if (argc == 2) {
            void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL | RTLD_FIRST);
            if (!handle) fprintf(stderr, "%s\n", dlerror());
            assert(handle);
            Class numberClass = (__bridge Class)dlsym(handle, "OBJC_CLASS_$_NSNumber");
            assert(numberClass);
            verify(numberClass);
            NSError *error = nil;
            NSNumber *number = [numberClass numberWithDouble:1.25];
            NSData *archive = [NSKeyedArchiver archivedDataWithRootObject:number requiringSecureCoding:YES error:&error];
            assert(archive && !error);
            NSKeyedUnarchiver *decoder = [[NSKeyedUnarchiver alloc] initForReadingFromData:archive error:&error];
            [decoder setClass:numberClass forClassName:@"NSNumber"];
            NSNumber *decoded = [decoder decodeObjectOfClass:numberClass forKey:NSKeyedArchiveRootObjectKey];
            [decoder finishDecoding];
            assert(decoded && decoded.doubleValue == 1.25 && !error);
        }
        puts("Foundation NSNumber ABI passed");
    }
}
