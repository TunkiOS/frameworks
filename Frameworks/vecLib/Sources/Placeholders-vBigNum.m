// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

void vA1024Shift(const vS1024 * _Nonnull a, uint32_t shiftAmount, vS1024 * _Nonnull result) { Stop(__func__); }
void vA256Shift(const vS256 * _Nonnull a, uint32_t shiftAmount, vS256 * _Nonnull result) { Stop(__func__); }
void vA512Shift(const vS512 * _Nonnull a, uint32_t shiftAmount, vS512 * _Nonnull result) { Stop(__func__); }
void vL1024Rotate(const vU1024 * _Nonnull a, uint32_t rotateAmount, vU1024 * _Nonnull result) { Stop(__func__); }
void vL256Rotate(const vU256 * _Nonnull a, uint32_t rotateAmount, vU256 * _Nonnull result) { Stop(__func__); }
void vL512Rotate(const vU512 * _Nonnull a, uint32_t rotateAmount, vU512 * _Nonnull result) { Stop(__func__); }
void vLL1024Shift(const vU1024 * _Nonnull a, uint32_t shiftAmount, vU1024 * _Nonnull result) { Stop(__func__); }
void vLL256Shift(const vU256 * _Nonnull a, uint32_t shiftAmount, vU256 * _Nonnull result) { Stop(__func__); }
void vLL512Shift(const vU512 * _Nonnull a, uint32_t shiftAmount, vU512 * _Nonnull result) { Stop(__func__); }
void vLR1024Shift(const vU1024 * _Nonnull a, uint32_t shiftAmount, vU1024 * _Nonnull result) { Stop(__func__); }
void vLR256Shift(const vU256 * _Nonnull a, uint32_t shiftAmount, vU256 * _Nonnull result) { Stop(__func__); }
void vLR512Shift(const vU512 * _Nonnull a, uint32_t shiftAmount, vU512 * _Nonnull result) { Stop(__func__); }
void vR1024Rotate(const vU1024 * _Nonnull a, uint32_t rotateAmount, vU1024 * _Nonnull result) { Stop(__func__); }
void vR256Rotate(const vU256 * _Nonnull a, uint32_t rotateAmount, vU256 * _Nonnull result) { Stop(__func__); }
void vR512Rotate(const vU512 * _Nonnull a, uint32_t rotateAmount, vU512 * _Nonnull result) { Stop(__func__); }
void vS1024Add(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) { Stop(__func__); }
void vS1024AddS(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) { Stop(__func__); }
void vS1024Divide(const vS1024 * _Nonnull numerator, const vS1024 * _Nonnull divisor, vS1024 * _Nonnull result, vS1024 * _Nullable remainder) { Stop(__func__); }
void vS1024HalfMultiply(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) { Stop(__func__); }
void vS1024Mod(const vS1024 * _Nonnull numerator, const vS1024 * _Nonnull divisor, vS1024 * _Nonnull remainder) { Stop(__func__); }
void vS1024Neg(const vS1024 * _Nonnull a, vS1024 * _Nonnull result) { Stop(__func__); }
void vS1024Sub(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) { Stop(__func__); }
void vS1024SubS(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) { Stop(__func__); }
void vS128FullMultiply(const vS128 * _Nonnull a, const vS128 * _Nonnull b, vS256 * _Nonnull result) { Stop(__func__); }
void vS256Add(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) { Stop(__func__); }
void vS256AddS(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) { Stop(__func__); }
void vS256Divide(const vS256 * _Nonnull numerator, const vS256 * _Nonnull divisor, vS256 * _Nonnull result, vS256 * _Nullable remainder) { Stop(__func__); }
void vS256FullMultiply(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS512 * _Nonnull result) { Stop(__func__); }
void vS256HalfMultiply(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) { Stop(__func__); }
void vS256Mod(const vS256 * _Nonnull numerator, const vS256 * _Nonnull divisor, vS256 * _Nonnull remainder) { Stop(__func__); }
void vS256Neg(const vS256 * _Nonnull a, vS256 * _Nonnull result) { Stop(__func__); }
void vS256Sub(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) { Stop(__func__); }
void vS256SubS(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) { Stop(__func__); }
void vS512Add(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) { Stop(__func__); }
void vS512AddS(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) { Stop(__func__); }
void vS512Divide(const vS512 * _Nonnull numerator, const vS512 * _Nonnull divisor, vS512 * _Nonnull result, vS512 * _Nullable remainder) { Stop(__func__); }
void vS512FullMultiply(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS1024 * _Nonnull result) { Stop(__func__); }
void vS512HalfMultiply(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) { Stop(__func__); }
void vS512Mod(const vS512 * _Nonnull numerator, const vS512 * _Nonnull divisor, vS512 * _Nonnull remainder) { Stop(__func__); }
void vS512Neg(const vS512 * _Nonnull a, vS512 * _Nonnull result) { Stop(__func__); }
void vS512Sub(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) { Stop(__func__); }
void vS512SubS(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) { Stop(__func__); }
void vU1024Add(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) { Stop(__func__); }
void vU1024AddS(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) { Stop(__func__); }
void vU1024Divide(const vU1024 * _Nonnull numerator, const vU1024 * _Nonnull divisor, vU1024 * _Nonnull result, vU1024 * _Nullable remainder) { Stop(__func__); }
void vU1024HalfMultiply(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) { Stop(__func__); }
void vU1024Mod(const vU1024 * _Nonnull numerator, const vU1024 * _Nonnull divisor, vU1024 * _Nonnull remainder) { Stop(__func__); }
void vU1024Neg(const vU1024 * _Nonnull a, vU1024 * _Nonnull result) { Stop(__func__); }
void vU1024Sub(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) { Stop(__func__); }
void vU1024SubS(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) { Stop(__func__); }
void vU128FullMultiply(const vU128 * _Nonnull a, const vU128 * _Nonnull b, vU256 * _Nonnull result) { Stop(__func__); }
void vU256Add(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) { Stop(__func__); }
void vU256AddS(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) { Stop(__func__); }
void vU256Divide(const vU256 * _Nonnull numerator, const vU256 * _Nonnull divisor, vU256 * _Nonnull result, vU256 * _Nullable remainder) { Stop(__func__); }
void vU256FullMultiply(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU512 * _Nonnull result) { Stop(__func__); }
void vU256HalfMultiply(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) { Stop(__func__); }
void vU256Mod(const vU256 * _Nonnull numerator, const vU256 * _Nonnull divisor, vU256 * _Nonnull remainder) { Stop(__func__); }
void vU256Neg(const vU256 * _Nonnull a, vU256 * _Nonnull result) { Stop(__func__); }
void vU256Sub(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) { Stop(__func__); }
void vU256SubS(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) { Stop(__func__); }
void vU512Add(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) { Stop(__func__); }
void vU512AddS(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) { Stop(__func__); }
void vU512Divide(const vU512 * _Nonnull numerator, const vU512 * _Nonnull divisor, vU512 * _Nonnull result, vU512 * _Nullable remainder) { Stop(__func__); }
void vU512FullMultiply(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU1024 * _Nonnull result) { Stop(__func__); }
void vU512HalfMultiply(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) { Stop(__func__); }
void vU512Mod(const vU512 * _Nonnull numerator, const vU512 * _Nonnull divisor, vU512 * _Nonnull remainder) { Stop(__func__); }
void vU512Neg(const vU512 * _Nonnull a, vU512 * _Nonnull result) { Stop(__func__); }
void vU512Sub(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) { Stop(__func__); }
void vU512SubS(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) { Stop(__func__); }
