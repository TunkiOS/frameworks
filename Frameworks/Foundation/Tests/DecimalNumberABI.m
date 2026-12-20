#import <Foundation/Foundation.h>
#include <assert.h>
#include <dlfcn.h>
#include <stdio.h>
#include <math.h>

@interface TestDecimalBehavior : NSObject <NSDecimalNumberBehaviors>
@property BOOL witnessedDivideByZero;
@property Class decimalClass;
@end
@implementation TestDecimalBehavior
- (NSRoundingMode)roundingMode { return NSRoundBankers; }
- (short)scale { return 2; }
- (NSDecimalNumber *)exceptionDuringOperation:(SEL)operation error:(NSCalculationError)error leftOperand:(NSDecimalNumber *)left rightOperand:(NSDecimalNumber *)right {
    if (error == NSCalculationDivideByZero) {
        self.witnessedDivideByZero = YES;
        return [self.decimalClass decimalNumberWithString:@"42"];
    }
    return nil;
}
@end

static void equalText(NSDecimalNumber *number, NSString *expected) {
    if (![number.stringValue isEqualToString:expected]) {
        fprintf(stderr, "Decimal text %s expected %s\n", number.stringValue.UTF8String, expected.UTF8String);
        abort();
    }
}

static void verify(Class numberClass, Class handlerClass) {
    NSDecimalNumber *price = [numberClass decimalNumberWithString:@"19.99"], *quantity = [numberClass decimalNumberWithString:@"3"];
    equalText(price, @"19.99");
    equalText([price decimalNumberByMultiplyingBy:quantity], @"59.97");
    equalText([price decimalNumberByAdding:quantity], @"22.99");
    equalText([price decimalNumberBySubtracting:quantity], @"16.99");
    assert(fabs(price.doubleValue - 19.99) < 1e-12 && price.longLongValue == 19 && price.intValue == 19);
    assert([price compare:quantity] == NSOrderedDescending);
    assert([quantity compare:[numberClass decimalNumberWithMantissa:3 exponent:0 isNegative:NO]] == NSOrderedSame);
    assert(strcmp(price.objCType, "d") == 0);
    assert([numberClass zero] == [numberClass zero]);
    equalText([numberClass one], @"1"); equalText([numberClass notANumber], @"NaN");
    equalText([numberClass decimalNumberWithString:@"1,5" locale:@{NSLocaleDecimalSeparator: @","}], @"1.5");
    assert([[price descriptionWithLocale:@{NSLocaleDecimalSeparator: @","}] isEqualToString:@"19,99"]);
    NSDecimal exact = price.decimalValue;
    assert([NSDecimalString(&exact, nil) isEqualToString:@"19.99"]);
    equalText([numberClass decimalNumberWithDecimal:exact], @"19.99");
    equalText((NSDecimalNumber *)[numberClass numberWithInt:-7], @"-7"); equalText((NSDecimalNumber *)[numberClass numberWithDouble:0.1], @"0.1");
    equalText([[numberClass alloc] initWithDouble:13291.571428571429], @"13291.571428571430912");
    equalText([numberClass decimalNumberWithMantissa:0 exponent:5 isNegative:YES], @"NaN");
    equalText([quantity decimalNumberByRaisingToPower:4], @"81");
    equalText([price decimalNumberByMultiplyingByPowerOf10:-4], @"0.001999");
    equalText([[numberClass one] decimalNumberByAdding:(NSDecimalNumber *)@2.5], @"3.5");

    NSDecimalNumberHandler *cents = [handlerClass decimalNumberHandlerWithRoundingMode:NSRoundBankers scale:2
        raiseOnExactness:NO raiseOnOverflow:NO raiseOnUnderflow:NO raiseOnDivideByZero:NO];
    assert(cents && cents.roundingMode == NSRoundBankers && cents.scale == 2);
    equalText([price decimalNumberByDividingBy:quantity withBehavior:cents], @"6.66");
    equalText([[numberClass decimalNumberWithString:@"2.345"] decimalNumberByRoundingAccordingToBehavior:cents], @"2.34");
    equalText([[numberClass one] decimalNumberByDividingBy:[numberClass zero] withBehavior:cents], @"NaN");
    TestDecimalBehavior *behavior = [TestDecimalBehavior new]; behavior.decimalClass = numberClass;
    equalText([[numberClass one] decimalNumberByDividingBy:[numberClass zero] withBehavior:behavior], @"42");
    assert(behavior.witnessedDivideByZero);
    assert([numberClass defaultBehavior] == [handlerClass defaultDecimalNumberHandler]);
    [numberClass setDefaultBehavior:cents];
    assert([numberClass defaultBehavior] == cents && [NSThread currentThread].threadDictionary[@"NSDecimalNumberBehaviors"] == cents);
    equalText([price decimalNumberByDividingBy:quantity], @"6.66");
    [[NSThread currentThread].threadDictionary removeObjectForKey:@"NSDecimalNumberBehaviors"];
    @try {
        [[numberClass one] decimalNumberByDividingBy:[numberClass zero]];
        assert(false);
    } @catch (NSException *exception) {
        assert([exception.name isEqualToString:NSDecimalNumberDivideByZeroException]);
    }
}

int main(int argc, const char *argv[]) {
    @autoreleasepool {
        Class hostNumber = NSDecimalNumber.class, hostHandler = NSDecimalNumberHandler.class;
        verify(hostNumber, hostHandler);
        NSData *hostArchive = [NSKeyedArchiver archivedDataWithRootObject:[hostNumber decimalNumberWithString:@"-123.456"] requiringSecureCoding:YES error:NULL];
        NSData *hostSettings = [NSKeyedArchiver archivedDataWithRootObject:[hostHandler decimalNumberHandlerWithRoundingMode:NSRoundBankers scale:-2 raiseOnExactness:YES raiseOnOverflow:NO raiseOnUnderflow:YES raiseOnDivideByZero:NO] requiringSecureCoding:NO error:NULL];
        assert(hostArchive && hostSettings);
        if (argc == 2) {
            void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL | RTLD_FIRST);
            if (!handle) fprintf(stderr, "%s\n", dlerror());
            assert(handle);
            Class numberClass = (__bridge Class)dlsym(handle, "OBJC_CLASS_$_NSDecimalNumber");
            Class handlerClass = (__bridge Class)dlsym(handle, "OBJC_CLASS_$_NSDecimalNumberHandler");
            assert(numberClass && handlerClass);
            verify(numberClass, handlerClass);
            NSError *error = nil;
            NSKeyedUnarchiver *decoder = [[NSKeyedUnarchiver alloc] initForReadingFromData:hostArchive error:&error];
            [decoder setClass:numberClass forClassName:@"NSDecimalNumberPlaceholder"];
            NSDecimalNumber *number = [decoder decodeObjectOfClass:numberClass forKey:NSKeyedArchiveRootObjectKey];
            [decoder finishDecoding];
            if (!number || error) fprintf(stderr,"archive decode: %s\n", error.description.UTF8String);
            assert(number && !error);
            equalText(number, @"-123.456");
            NSData *nativeArchive = [NSKeyedArchiver archivedDataWithRootObject:number requiringSecureCoding:YES error:&error];
            if (!nativeArchive || error) fprintf(stderr,"archive encode: %s\n", error.description.UTF8String);
            assert(nativeArchive && !error);
            decoder = [[NSKeyedUnarchiver alloc] initForReadingFromData:nativeArchive error:&error];
            [decoder setClass:numberClass forClassName:@"NSDecimalNumber"];
            NSDecimalNumber *copy = [decoder decodeObjectOfClass:numberClass forKey:NSKeyedArchiveRootObjectKey];
            [decoder finishDecoding];
            equalText(copy, @"-123.456");
            decoder = [[NSKeyedUnarchiver alloc] initForReadingFromData:hostSettings error:&error];
            [decoder setClass:handlerClass forClassName:@"NSDecimalNumberHandler"];
            decoder.requiresSecureCoding = NO;
            NSDecimalNumberHandler *decodedHandler = [decoder decodeObjectForKey:NSKeyedArchiveRootObjectKey];
            [decoder finishDecoding];
            assert(decodedHandler && decodedHandler.scale == -2 && decodedHandler.roundingMode == NSRoundBankers);
        }
        puts("Foundation decimal number ABI passed");
    }
}
