#pragma once
#import <Foundation/NSValue.h>
#import <Foundation/NSDecimal.h>

#ifdef __OBJC__
@class NSDecimalNumber;
@class NSString;
#pragma clang assume_nonnull begin

/// Exception raised when a calculation loses digits under a strict behavior.
extern NSExceptionName const NSDecimalNumberExactnessException;
/// Exception raised when a calculation exceeds the exponent range.
extern NSExceptionName const NSDecimalNumberOverflowException;
/// Exception raised when a calculation falls below the exponent range.
extern NSExceptionName const NSDecimalNumberUnderflowException;
/// Exception raised when a decimal is divided by zero.
extern NSExceptionName const NSDecimalNumberDivideByZeroException;

/// Controls rounding and handling of calculation errors.
@protocol NSDecimalNumberBehaviors
/// Returns the rule used when decimal digits are discarded.
- (NSRoundingMode)roundingMode;
/// Returns the requested number of decimal places.
- (short)scale;
/// Handles a calculation error and can supply a replacement result.
- (nullable NSDecimalNumber *)exceptionDuringOperation:(SEL)operation error:(NSCalculationError)error leftOperand:(NSDecimalNumber *)leftOperand rightOperand:(nullable NSDecimalNumber *)rightOperand;
@end

/// An immutable decimal number with up to 128 bits of coefficient precision.
__attribute__((swift_attr("@Sendable")))
@interface NSDecimalNumber : NSNumber
/// Creates a number from an unsigned mantissa, exponent, and sign.
- (instancetype)initWithMantissa:(unsigned long long)mantissa exponent:(short)exponent isNegative:(BOOL)flag;
/// Creates a number from an existing decimal structure.
- (instancetype)initWithDecimal:(NSDecimal)dcm __attribute__((objc_designated_initializer));
/// Creates a number from decimal text.
- (instancetype)initWithString:(nullable NSString *)numberValue;
/// Creates a number using a locale-specific decimal separator.
- (instancetype)initWithString:(nullable NSString *)numberValue locale:(nullable id)locale;
/// Formats the number using the supplied locale.
- (NSString *)descriptionWithLocale:(nullable id)locale;
/// Returns the stored decimal representation.
@property (readonly) NSDecimal decimalValue;
/// Builds a decimal from its mantissa and exponent.
+ (NSDecimalNumber *)decimalNumberWithMantissa:(unsigned long long)mantissa exponent:(short)exponent isNegative:(BOOL)flag;
/// Builds a number with the supplied decimal representation.
+ (NSDecimalNumber *)decimalNumberWithDecimal:(NSDecimal)dcm;
/// Builds a number by parsing decimal text.
+ (NSDecimalNumber *)decimalNumberWithString:(nullable NSString *)numberValue;
/// Builds a number by parsing localized decimal text.
+ (NSDecimalNumber *)decimalNumberWithString:(nullable NSString *)numberValue locale:(nullable id)locale;
/// Returns the decimal constant zero.
@property (class, readonly, copy) NSDecimalNumber *zero;
/// Returns the decimal constant one.
@property (class, readonly, copy) NSDecimalNumber *one;
/// Returns the most negative representable decimal.
@property (class, readonly, copy) NSDecimalNumber *minimumDecimalNumber;
/// Returns the largest representable decimal.
@property (class, readonly, copy) NSDecimalNumber *maximumDecimalNumber;
/// Returns the invalid decimal value.
@property (class, readonly, copy) NSDecimalNumber *notANumber;
/// Adds another decimal with the current default behavior.
- (NSDecimalNumber *)decimalNumberByAdding:(NSDecimalNumber *)decimalNumber;
/// Adds another decimal with the supplied behavior.
- (NSDecimalNumber *)decimalNumberByAdding:(NSDecimalNumber *)decimalNumber withBehavior:(nullable id <NSDecimalNumberBehaviors>)behavior;
/// Subtracts another decimal with the default behavior.
- (NSDecimalNumber *)decimalNumberBySubtracting:(NSDecimalNumber *)decimalNumber;
/// Subtracts another decimal with the supplied behavior.
- (NSDecimalNumber *)decimalNumberBySubtracting:(NSDecimalNumber *)decimalNumber withBehavior:(nullable id <NSDecimalNumberBehaviors>)behavior;
/// Multiplies by another decimal with the default behavior.
- (NSDecimalNumber *)decimalNumberByMultiplyingBy:(NSDecimalNumber *)decimalNumber;
/// Multiplies by another decimal with the supplied behavior.
- (NSDecimalNumber *)decimalNumberByMultiplyingBy:(NSDecimalNumber *)decimalNumber withBehavior:(nullable id <NSDecimalNumberBehaviors>)behavior;
/// Divides by another decimal with the default behavior.
- (NSDecimalNumber *)decimalNumberByDividingBy:(NSDecimalNumber *)decimalNumber;
/// Divides by another decimal with the supplied behavior.
- (NSDecimalNumber *)decimalNumberByDividingBy:(NSDecimalNumber *)decimalNumber withBehavior:(nullable id <NSDecimalNumberBehaviors>)behavior;
/// Raises the number to a power with the default behavior.
- (NSDecimalNumber *)decimalNumberByRaisingToPower:(NSUInteger)power;
/// Raises the number to a power with the supplied behavior.
- (NSDecimalNumber *)decimalNumberByRaisingToPower:(NSUInteger)power withBehavior:(nullable id <NSDecimalNumberBehaviors>)behavior;
/// Scales the number by a power of ten with the default behavior.
- (NSDecimalNumber *)decimalNumberByMultiplyingByPowerOf10:(short)power;
/// Scales the number by a power of ten with the supplied behavior.
- (NSDecimalNumber *)decimalNumberByMultiplyingByPowerOf10:(short)power withBehavior:(nullable id <NSDecimalNumberBehaviors>)behavior;
/// Applies the rounding scale and mode of a behavior.
- (NSDecimalNumber *)decimalNumberByRoundingAccordingToBehavior:(nullable id <NSDecimalNumberBehaviors>)behavior;
/// Compares the value with another numeric object.
- (NSComparisonResult)compare:(NSNumber *)decimalNumber;
/// Gets or sets the current thread’s decimal behavior.
@property (class, strong) id <NSDecimalNumberBehaviors> defaultBehavior;
/// Returns the numeric Objective-C type encoding.
@property (readonly) const char *objCType __attribute__((objc_returns_inner_pointer));
/// Returns a binary floating-point approximation.
@property (readonly) double doubleValue;
@end

/// A configurable behavior that rounds results and optionally raises exceptions.
__attribute__((swift_attr("@Sendable")))
@interface NSDecimalNumberHandler : NSObject <NSDecimalNumberBehaviors, NSCoding>
/// Returns the shared default behavior handler.
@property (class, readonly, strong) NSDecimalNumberHandler *defaultDecimalNumberHandler;
/// Creates a handler with the specified scale, rounding mode, and error handling.
- (instancetype)initWithRoundingMode:(NSRoundingMode)roundingMode scale:(short)scale raiseOnExactness:(BOOL)exact raiseOnOverflow:(BOOL)overflow raiseOnUnderflow:(BOOL)underflow raiseOnDivideByZero:(BOOL)divideByZero __attribute__((objc_designated_initializer));
/// Creates a handler with the specified calculation settings.
+ (instancetype)decimalNumberHandlerWithRoundingMode:(NSRoundingMode)roundingMode scale:(short)scale raiseOnExactness:(BOOL)exact raiseOnOverflow:(BOOL)overflow raiseOnUnderflow:(BOOL)underflow raiseOnDivideByZero:(BOOL)divideByZero;
@end

@interface NSNumber (NSDecimalNumberExtensions)
/// Returns a decimal representation of the number.
@property (readonly) NSDecimal decimalValue;
@end

#pragma clang assume_nonnull end
#endif
