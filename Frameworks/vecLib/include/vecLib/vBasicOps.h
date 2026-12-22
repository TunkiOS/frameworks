#pragma once
#include <os/availability.h>
#include <stdint.h>
#include <vecLib/vecLibTypes.h>
#include <TargetConditionals.h>
#include <os/availability.h>
#ifdef __x86_64__
#include <immintrin.h>
#else

#ifdef __ARM_NEON
#include <arm_neon.h>
#endif
#endif

#ifdef __cplusplus
extern "C" {
#endif

extern vUInt8 vU8Divide(vUInt8 vN, vUInt8 vD, vUInt8 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt8 vS8Divide(vSInt8 vN, vSInt8 vD, vSInt8 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt16 vU16Divide(vUInt16 vN, vUInt16 vD, vUInt16 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt16 vS16Divide(vSInt16 vN, vSInt16 vD, vSInt16 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU32Divide(vUInt32 vN, vUInt32 vD, vUInt32 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS32Divide(vSInt32 vN, vSInt32 vD, vSInt32 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU64Divide(vUInt32 vN, vUInt32 vD, vUInt32 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS64Divide(vSInt32 vN, vSInt32 vD, vSInt32 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU128Divide(vUInt32 vN, vUInt32 vD, vUInt32 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS128Divide(vSInt32 vN, vSInt32 vD, vSInt32 * _Nullable vRemainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt8 vU8HalfMultiply(vUInt8 vA, vUInt8 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt8 vS8HalfMultiply(vSInt8 vA, vSInt8 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU32HalfMultiply(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS32HalfMultiply(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
#ifndef __x86_64__
extern vUInt32 vU32FullMulEven(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU32FullMulOdd(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
#endif
extern vSInt32 vS32FullMulEven(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS32FullMulOdd(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU64FullMulEven(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU64FullMulOdd(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU64HalfMultiply(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS64HalfMultiply(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS64FullMulEven(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS64FullMulOdd(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU128HalfMultiply(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS128HalfMultiply(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU64SubS(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU128Sub(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU128SubS(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS128Sub(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS64SubS(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS128SubS(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU64AddS(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU128Add(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU128AddS(vUInt32 vA, vUInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS64AddS(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS128Add(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS128AddS(vSInt32 vA, vSInt32 vB) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU64Neg(vUInt32 vA) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS64Neg(vSInt32 vA) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vU128Neg(vUInt32 vA) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern vSInt32 vS128Neg(vSInt32 vA) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);
#ifndef __x86_64__
extern vUInt32 vLL64Shift(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
#endif
extern vUInt32 vA64Shift(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
#ifndef __x86_64__
extern vUInt32 vLR64Shift(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
#endif
extern vUInt32 vLL64Shift2(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vA64Shift2(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vLR64Shift2(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vLL128Shift(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vLR128Shift(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vA128Shift(vUInt32 vA, vUInt8 vShiftFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vL64Rotate(vUInt32 vA, vUInt8 vRotateFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vR64Rotate(vUInt32 vA, vUInt8 vRotateFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vL64Rotate2(vUInt32 vA, vUInt8 vRotateFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vR64Rotate2(vUInt32 vA, vUInt8 vRotateFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vL128Rotate(vUInt32 vA, vUInt8 vRotateFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);
extern vUInt32 vR128Rotate(vUInt32 vA, vUInt8 vRotateFactor) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, watchos, tvos);

#ifdef __cplusplus
}
#endif
