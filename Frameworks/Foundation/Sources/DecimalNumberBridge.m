#import <Foundation/NSDecimalNumber.h>

NSExceptionName const NSDecimalNumberExactnessException = @"NSDecimalNumberExactnessException";
NSExceptionName const NSDecimalNumberOverflowException = @"NSDecimalNumberOverflowException";
NSExceptionName const NSDecimalNumberUnderflowException = @"NSDecimalNumberUnderflowException";
NSExceptionName const NSDecimalNumberDivideByZeroException = @"NSDecimalNumberDivideByZeroException";

@interface NSDecimalNumber (DecimalStringBoundary)
- (void)_initializeDecimalString:(id)text locale:(id)locale;
- (id)_decimalStringObjectWithLocale:(id)locale;
@end

@implementation NSDecimalNumber (DecimalCreation)
- (instancetype)initWithString:(NSString *)text {
    return [self initWithString:text locale:nil];
}
- (instancetype)initWithString:(NSString *)text locale:(id)locale {
    self = [self init];
    if (self) [self _initializeDecimalString:text locale:locale];
    return self;
}
+ (NSDecimalNumber *)decimalNumberWithDecimal:(NSDecimal)value {
    return [[self alloc] initWithDecimal:value];
}
+ (NSDecimalNumber *)decimalNumberWithMantissa:(unsigned long long)mantissa exponent:(short)exponent isNegative:(BOOL)negative {
    return [[self alloc] initWithMantissa:mantissa exponent:exponent isNegative:negative];
}
+ (NSDecimalNumber *)decimalNumberWithString:(NSString *)text {
    return [[self alloc] initWithString:text];
}
+ (NSDecimalNumber *)decimalNumberWithString:(NSString *)text locale:(id)locale {
    return [[self alloc] initWithString:text locale:locale];
}
- (NSString *)stringValue { return [self _decimalStringObjectWithLocale:nil]; }
- (NSString *)description { return [self _decimalStringObjectWithLocale:nil]; }
- (NSString *)descriptionWithLocale:(id)locale { return [self _decimalStringObjectWithLocale:locale]; }
@end

@implementation NSDecimalNumberHandler (DecimalHandlerCreation)
+ (instancetype)decimalNumberHandlerWithRoundingMode:(NSRoundingMode)roundingMode scale:(short)scale raiseOnExactness:(BOOL)exact raiseOnOverflow:(BOOL)overflow raiseOnUnderflow:(BOOL)underflow raiseOnDivideByZero:(BOOL)divideByZero {
    return [[self alloc] initWithRoundingMode:roundingMode scale:scale raiseOnExactness:exact raiseOnOverflow:overflow raiseOnUnderflow:underflow raiseOnDivideByZero:divideByZero];
}
@end
