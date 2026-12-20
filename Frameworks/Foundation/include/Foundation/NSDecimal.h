#pragma once
#import <Foundation/NSObjCRuntime.h>
#include <limits.h>

/// Specifies how a decimal calculation rounds discarded digits.
typedef CF_ENUM(NSUInteger, NSRoundingMode) {
    NSRoundPlain,
    NSRoundDown,
    NSRoundUp,
    NSRoundBankers
};

/// Status of a decimal calculation.
typedef CF_ENUM(NSUInteger, NSCalculationError) {
    NSCalculationNoError = 0,
    NSCalculationLossOfPrecision,
    NSCalculationUnderflow,
    NSCalculationOverflow,
    NSCalculationDivideByZero
};

#define NSDecimalMaxSize (8)
#define NSDecimalNoScale SHRT_MAX

/// A base-10 value stored as a sign, exponent and up to eight binary words.
typedef struct __attribute__((swift_attr("@Sendable"))) {
    signed int _exponent:8;
    unsigned int _length:4;
    unsigned int _isNegative:1;
    unsigned int _isCompact:1;
    unsigned int _reserved:18;
    unsigned short _mantissa[NSDecimalMaxSize];
} NSDecimal;

/// Reports whether the decimal represents an invalid numeric value.
static __inline__ __attribute__((always_inline)) BOOL NSDecimalIsNotANumber(const NSDecimal *value) {
    return value->_length == 0 && value->_isNegative;
}

/// Copies all stored bytes of a decimal value.
extern void NSDecimalCopy(NSDecimal *destination, const NSDecimal *source);
/// Removes redundant factors of ten from the coefficient.
extern void NSDecimalCompact(NSDecimal *number);
/// Compares the numeric values of two decimals.
extern NSComparisonResult NSDecimalCompare(const NSDecimal *leftOperand, const NSDecimal *rightOperand);
/// Rounds a value to a specified number of decimal places.
extern void NSDecimalRound(NSDecimal *result, const NSDecimal *number, NSInteger scale, NSRoundingMode roundingMode);
/// Aligns two decimals to a common exponent.
extern NSCalculationError NSDecimalNormalize(NSDecimal *number1, NSDecimal *number2, NSRoundingMode roundingMode);
/// Adds two decimals.
extern NSCalculationError NSDecimalAdd(NSDecimal *result, const NSDecimal *leftOperand, const NSDecimal *rightOperand, NSRoundingMode roundingMode);
/// Subtracts the right operand from the left operand.
extern NSCalculationError NSDecimalSubtract(NSDecimal *result, const NSDecimal *leftOperand, const NSDecimal *rightOperand, NSRoundingMode roundingMode);
/// Multiplies the two operands.
extern NSCalculationError NSDecimalMultiply(NSDecimal *result, const NSDecimal *leftOperand, const NSDecimal *rightOperand, NSRoundingMode roundingMode);
/// Divides the left operand by the right operand.
extern NSCalculationError NSDecimalDivide(NSDecimal *result, const NSDecimal *leftOperand, const NSDecimal *rightOperand, NSRoundingMode roundingMode);
/// Raises a decimal to a nonnegative integral power.
extern NSCalculationError NSDecimalPower(NSDecimal *result, const NSDecimal *number, NSUInteger power, NSRoundingMode roundingMode);
/// Changes a decimal by a power of ten.
extern NSCalculationError NSDecimalMultiplyByPowerOf10(NSDecimal *result, const NSDecimal *number, short power, NSRoundingMode roundingMode);
#ifdef __OBJC__
@class NSString;
/// Formats a decimal with the locale's decimal separator.
extern NSString * _Nonnull NSDecimalString(const NSDecimal *number, id _Nullable locale);
#endif
