// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

vUInt32 vA128Shift(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
vUInt32 vA64Shift(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
vUInt32 vA64Shift2(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
vUInt32 vL128Rotate(vUInt32 vA, vUInt8 vRotateFactor) { Stop(__func__); }
vUInt32 vL64Rotate(vUInt32 vA, vUInt8 vRotateFactor) { Stop(__func__); }
vUInt32 vL64Rotate2(vUInt32 vA, vUInt8 vRotateFactor) { Stop(__func__); }
vUInt32 vLL128Shift(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
#ifndef __x86_64__
vUInt32 vLL64Shift(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
#endif
vUInt32 vLL64Shift2(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
vUInt32 vLR128Shift(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
#ifndef __x86_64__
vUInt32 vLR64Shift(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
#endif
vUInt32 vLR64Shift2(vUInt32 vA, vUInt8 vShiftFactor) { Stop(__func__); }
vUInt32 vR128Rotate(vUInt32 vA, vUInt8 vRotateFactor) { Stop(__func__); }
vUInt32 vR64Rotate(vUInt32 vA, vUInt8 vRotateFactor) { Stop(__func__); }
vUInt32 vR64Rotate2(vUInt32 vA, vUInt8 vRotateFactor) { Stop(__func__); }
vSInt32 vS128Add(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS128AddS(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS128Divide(vSInt32 vN, vSInt32 vD, vSInt32 * _Nullable vRemainder) { Stop(__func__); }
vSInt32 vS128HalfMultiply(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS128Neg(vSInt32 vA) { Stop(__func__); }
vSInt32 vS128Sub(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS128SubS(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt16 vS16Divide(vSInt16 vN, vSInt16 vD, vSInt16 * _Nullable vRemainder) { Stop(__func__); }
vSInt32 vS32Divide(vSInt32 vN, vSInt32 vD, vSInt32 * _Nullable vRemainder) { Stop(__func__); }
vSInt32 vS32FullMulEven(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS32FullMulOdd(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS32HalfMultiply(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS64AddS(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS64Divide(vSInt32 vN, vSInt32 vD, vSInt32 * _Nullable vRemainder) { Stop(__func__); }
vSInt32 vS64FullMulEven(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS64FullMulOdd(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS64HalfMultiply(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt32 vS64Neg(vSInt32 vA) { Stop(__func__); }
vSInt32 vS64SubS(vSInt32 vA, vSInt32 vB) { Stop(__func__); }
vSInt8 vS8Divide(vSInt8 vN, vSInt8 vD, vSInt8 * _Nullable vRemainder) { Stop(__func__); }
vSInt8 vS8HalfMultiply(vSInt8 vA, vSInt8 vB) { Stop(__func__); }
vUInt32 vU128Add(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU128AddS(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU128Divide(vUInt32 vN, vUInt32 vD, vUInt32 * _Nullable vRemainder) { Stop(__func__); }
vUInt32 vU128HalfMultiply(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU128Neg(vUInt32 vA) { Stop(__func__); }
vUInt32 vU128Sub(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU128SubS(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt16 vU16Divide(vUInt16 vN, vUInt16 vD, vUInt16 * _Nullable vRemainder) { Stop(__func__); }
vUInt32 vU32Divide(vUInt32 vN, vUInt32 vD, vUInt32 * _Nullable vRemainder) { Stop(__func__); }
#ifndef __x86_64__
vUInt32 vU32FullMulEven(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
#endif
#ifndef __x86_64__
vUInt32 vU32FullMulOdd(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
#endif
vUInt32 vU32HalfMultiply(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU64AddS(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU64Divide(vUInt32 vN, vUInt32 vD, vUInt32 * _Nullable vRemainder) { Stop(__func__); }
vUInt32 vU64FullMulEven(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU64FullMulOdd(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU64HalfMultiply(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt32 vU64Neg(vUInt32 vA) { Stop(__func__); }
vUInt32 vU64SubS(vUInt32 vA, vUInt32 vB) { Stop(__func__); }
vUInt8 vU8Divide(vUInt8 vN, vUInt8 vD, vUInt8 * _Nullable vRemainder) { Stop(__func__); }
vUInt8 vU8HalfMultiply(vUInt8 vA, vUInt8 vB) { Stop(__func__); }
