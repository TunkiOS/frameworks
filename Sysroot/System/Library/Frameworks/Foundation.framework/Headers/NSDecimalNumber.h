/* Decimal numbers as objects. See NSDecimalNumber and
 * NSDecimalNumberHandler in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_DECIMALNUMBER_H
#define _SYSROOT_NS_DECIMALNUMBER_H

#include <Foundation/NSDecimal.h>
#include <Foundation/NSException.h>
#include <Foundation/NSValue.h>

@class NSDecimalNumber, NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT const NSExceptionName NSDecimalNumberExactnessException;
FOUNDATION_EXPORT const NSExceptionName NSDecimalNumberOverflowException;
FOUNDATION_EXPORT const NSExceptionName NSDecimalNumberUnderflowException;
FOUNDATION_EXPORT const NSExceptionName NSDecimalNumberDivideByZeroException;

/* How results are rounded, and what becomes of errors: a number to use as
 * the result, or null for the one computed. */
@protocol NSDecimalNumberBehaviors
- (NSRoundingMode)roundingMode;
- (short)scale;
- (nullable NSDecimalNumber *)exceptionDuringOperation:(SEL)operation
                                                 error:(NSCalculationError)error
                                           leftOperand:(NSDecimalNumber *)left
                                          rightOperand:(nullable NSDecimalNumber *)right;
@end

FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSDecimalNumber : NSNumber

- (instancetype)initWithMantissa:(unsigned long long)mantissa exponent:(short)exponent isNegative:(BOOL)negative;
/* Swift's Decimal is another type than the structure, and the overlay has these for it. */
- (instancetype)initWithDecimal:(NSDecimal)value NS_DESIGNATED_INITIALIZER NS_REFINED_FOR_SWIFT;
- (instancetype)initWithString:(nullable NSString *)text;
- (instancetype)initWithString:(nullable NSString *)text locale:(nullable id)locale;
+ (NSDecimalNumber *)decimalNumberWithMantissa:(unsigned long long)mantissa exponent:(short)exponent isNegative:(BOOL)negative;
+ (NSDecimalNumber *)decimalNumberWithDecimal:(NSDecimal)value NS_REFINED_FOR_SWIFT;
+ (NSDecimalNumber *)decimalNumberWithString:(nullable NSString *)text;
+ (NSDecimalNumber *)decimalNumberWithString:(nullable NSString *)text locale:(nullable id)locale;

@property (class, readonly, copy) NSDecimalNumber *zero;
@property (class, readonly, copy) NSDecimalNumber *one;
@property (class, readonly, copy) NSDecimalNumber *minimumDecimalNumber;
@property (class, readonly, copy) NSDecimalNumber *maximumDecimalNumber;
@property (class, readonly, copy) NSDecimalNumber *notANumber __attribute__((__swift_name__("notANumber")));

@property (readonly) NSDecimal decimalValue NS_REFINED_FOR_SWIFT;
@property (readonly) double doubleValue;
@property (readonly) const char *objCType NS_RETURNS_INNER_POINTER;
- (NSString *)descriptionWithLocale:(nullable id)locale;
- (NSComparisonResult)compare:(NSNumber *)other;

/* Arithmetic, as the thread's default behavior or another says. */
@property (class, strong) id<NSDecimalNumberBehaviors> defaultBehavior;
- (NSDecimalNumber *)decimalNumberByAdding:(NSDecimalNumber *)other;
- (NSDecimalNumber *)decimalNumberByAdding:(NSDecimalNumber *)other withBehavior:(nullable id<NSDecimalNumberBehaviors>)behavior;
- (NSDecimalNumber *)decimalNumberBySubtracting:(NSDecimalNumber *)other;
- (NSDecimalNumber *)decimalNumberBySubtracting:(NSDecimalNumber *)other withBehavior:(nullable id<NSDecimalNumberBehaviors>)behavior;
- (NSDecimalNumber *)decimalNumberByMultiplyingBy:(NSDecimalNumber *)other;
- (NSDecimalNumber *)decimalNumberByMultiplyingBy:(NSDecimalNumber *)other withBehavior:(nullable id<NSDecimalNumberBehaviors>)behavior;
- (NSDecimalNumber *)decimalNumberByDividingBy:(NSDecimalNumber *)other;
- (NSDecimalNumber *)decimalNumberByDividingBy:(NSDecimalNumber *)other withBehavior:(nullable id<NSDecimalNumberBehaviors>)behavior;
- (NSDecimalNumber *)decimalNumberByRaisingToPower:(NSUInteger)power;
- (NSDecimalNumber *)decimalNumberByRaisingToPower:(NSUInteger)power withBehavior:(nullable id<NSDecimalNumberBehaviors>)behavior;
- (NSDecimalNumber *)decimalNumberByMultiplyingByPowerOf10:(short)power;
- (NSDecimalNumber *)decimalNumberByMultiplyingByPowerOf10:(short)power withBehavior:(nullable id<NSDecimalNumberBehaviors>)behavior;
- (NSDecimalNumber *)decimalNumberByRoundingAccordingToBehavior:(nullable id<NSDecimalNumberBehaviors>)behavior;

@end

/* A behavior given by its answers: which errors raise. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE
@interface NSDecimalNumberHandler : NSObject <NSDecimalNumberBehaviors, NSCoding>
@property (class, readonly, strong) NSDecimalNumberHandler *defaultDecimalNumberHandler;
- (instancetype)initWithRoundingMode:(NSRoundingMode)mode
                               scale:(short)scale
                    raiseOnExactness:(BOOL)exactness
                     raiseOnOverflow:(BOOL)overflow
                    raiseOnUnderflow:(BOOL)underflow
                 raiseOnDivideByZero:(BOOL)divideByZero NS_DESIGNATED_INITIALIZER;
+ (instancetype)decimalNumberHandlerWithRoundingMode:(NSRoundingMode)mode
                                               scale:(short)scale
                                    raiseOnExactness:(BOOL)exactness
                                     raiseOnOverflow:(BOOL)overflow
                                    raiseOnUnderflow:(BOOL)underflow
                                 raiseOnDivideByZero:(BOOL)divideByZero;
@end

@interface NSNumber (NSDecimalNumberExtensions)
@property (readonly) NSDecimal decimalValue NS_REFINED_FOR_SWIFT;
@end

NS_ASSUME_NONNULL_END

#endif
