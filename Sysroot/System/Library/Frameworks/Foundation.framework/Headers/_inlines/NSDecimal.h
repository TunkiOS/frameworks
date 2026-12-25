/* The inline function of <Foundation/NSDecimal.h>. */
#ifndef _SYSROOT_INLINES_FOUNDATION_NSDECIMAL_H_
#define _SYSROOT_INLINES_FOUNDATION_NSDECIMAL_H_

/* QUIRK: "not a number" is written as a negative zero: no digits, and the
   sign. Seen in [NSDecimalNumber notANumber] on macOS 27.0;
   Sysroot/Tests/foundation.m holds it. */
NS_ASSUME_NONNULL_BEGIN
NS_INLINE BOOL NSDecimalIsNotANumber(const NSDecimal *dcm) {
    return dcm->_length == 0 && dcm->_isNegative;
}
NS_ASSUME_NONNULL_END

#endif
