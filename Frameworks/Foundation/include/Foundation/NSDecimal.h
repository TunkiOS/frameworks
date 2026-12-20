#pragma once
#import <Foundation/NSObjCRuntime.h>
#include <limits.h>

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
static inline BOOL NSDecimalIsNotANumber(const NSDecimal *value) {
    return value->_length == 0 && value->_isNegative;
}
