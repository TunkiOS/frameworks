/* Decimal numbers with up to 38 digits, and their arithmetic. See "Decimal
 * Numbers" in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_DECIMAL_H
#define _SYSROOT_NS_DECIMAL_H

#include <Foundation/NSObjCRuntime.h>
#include <limits.h>

@class NSString;

NS_ASSUME_NONNULL_BEGIN

/* The mantissa is in 16-bit units, least significant first, and the value
 * is that times ten to the exponent. No units and a minus sign are "not a
 * number". */
#define NSDecimalMaxSize (8)
#define NSDecimalNoScale SHRT_MAX
typedef struct {
    signed int _exponent : 8;
    unsigned int _length : 4;
    unsigned int _isNegative : 1;
    unsigned int _isCompact : 1;
    unsigned int _reserved : 18;
    unsigned short _mantissa[NSDecimalMaxSize];
} NSDecimal NS_SWIFT_NAME(Decimal);

/* Halves away from zero, down, up, and halves to the even digit. */
typedef NS_ENUM(NSUInteger, NSRoundingMode) {
    NSRoundPlain NS_SWIFT_NAME(plain),
    NSRoundDown NS_SWIFT_NAME(down),
    NSRoundUp NS_SWIFT_NAME(up),
    NSRoundBankers NS_SWIFT_NAME(bankers)
} NS_SWIFT_NAME(NSDecimalNumber.RoundingMode);

/* What an operation had to do to its result. */
typedef NS_ENUM(NSUInteger, NSCalculationError) {
    NSCalculationNoError NS_SWIFT_NAME(noError) = 0,
    NSCalculationLossOfPrecision NS_SWIFT_NAME(lossOfPrecision),
    NSCalculationUnderflow NS_SWIFT_NAME(underflow),
    NSCalculationOverflow NS_SWIFT_NAME(overflow),
    NSCalculationDivideByZero NS_SWIFT_NAME(divideByZero)
} NS_SWIFT_NAME(NSDecimalNumber.CalculationError);

FOUNDATION_STATIC_INLINE BOOL NSDecimalIsNotANumber(const NSDecimal *number) {
    return number->_isNegative && !number->_length;
}

FOUNDATION_EXPORT void NSDecimalCopy(NSDecimal *result, const NSDecimal *number);
FOUNDATION_EXPORT void NSDecimalCompact(NSDecimal *number);
FOUNDATION_EXPORT NSComparisonResult NSDecimalCompare(const NSDecimal *left, const NSDecimal *right);
FOUNDATION_EXPORT void NSDecimalRound(NSDecimal *result, const NSDecimal *number, NSInteger scale, NSRoundingMode mode);
/* Gives both the same exponent. */
FOUNDATION_EXPORT NSCalculationError NSDecimalNormalize(NSDecimal *left, NSDecimal *right, NSRoundingMode mode);

FOUNDATION_EXPORT NSCalculationError NSDecimalAdd(NSDecimal *result, const NSDecimal *left, const NSDecimal *right, NSRoundingMode mode);
FOUNDATION_EXPORT NSCalculationError NSDecimalSubtract(NSDecimal *result, const NSDecimal *left, const NSDecimal *right, NSRoundingMode mode);
FOUNDATION_EXPORT NSCalculationError NSDecimalMultiply(NSDecimal *result, const NSDecimal *left, const NSDecimal *right, NSRoundingMode mode);
FOUNDATION_EXPORT NSCalculationError NSDecimalDivide(NSDecimal *result, const NSDecimal *left, const NSDecimal *right, NSRoundingMode mode);
FOUNDATION_EXPORT NSCalculationError NSDecimalPower(NSDecimal *result, const NSDecimal *number, NSUInteger power, NSRoundingMode mode);
FOUNDATION_EXPORT NSCalculationError NSDecimalMultiplyByPowerOf10(NSDecimal *result, const NSDecimal *number, short power, NSRoundingMode mode);

FOUNDATION_EXPORT NSString *NSDecimalString(const NSDecimal *number, id _Nullable locale);

NS_ASSUME_NONNULL_END

#endif
