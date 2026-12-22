#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern Fixed FixRatio(short numer, short denom) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fixed FixMul(Fixed a, Fixed b) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern short FixRound(Fixed x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fract Fix2Frac(Fixed x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 Fix2Long(Fixed x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fixed Long2Fix(SInt32 x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fixed Frac2Fix(Fract x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fract FracMul(Fract x, Fract y) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fixed FixDiv(Fixed x, Fixed y) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fract FracDiv(Fract x, Fract y) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fract FracSqrt(Fract x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fract FracSin(Fixed x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fract FracCos(Fixed x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fixed FixATan2(SInt32 x, SInt32 y) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern double Frac2X(Fract x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern double Fix2X(Fixed x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fixed X2Fix(double x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Fract X2Frac(double x) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern short WideCompare(const wide *target, const wide *source) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern wide *WideAdd(wide *target, const wide *source) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern wide *WideSubtract(wide *target, const wide *source) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern wide *WideNegate(wide *target) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern wide *WideShift(wide *target, SInt32 shift) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt32 WideSquareRoot(const wide *source) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern wide *WideMultiply(SInt32 multiplicand, SInt32 multiplier, wide *target) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 WideDivide(const wide *dividend, SInt32 divisor, SInt32 *remainder) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern wide *WideWideDivide(wide *dividend, SInt32 divisor, SInt32 *remainder) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern wide *WideBitShift(wide *target, SInt32 shift) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UnsignedFixed UnsignedFixedMulDiv(UnsignedFixed value, UnsignedFixed multiplier, UnsignedFixed divisor) API_DEPRECATED("No longer supported.", macos(10.4, 10.8));

#ifdef __cplusplus
}
#endif
