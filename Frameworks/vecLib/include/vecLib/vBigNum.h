#pragma once
#include <os/availability.h>
#include <stdint.h>
#include <vecLib/vecLibTypes.h>
#include <TargetConditionals.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

union API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios) vU128 {
    vUInt32 v;
    struct {
        vUInt32 v1;
    } vs;
    struct {
        uint32_t LSW;
        uint32_t d3;
        uint32_t d2;
        uint32_t MSW;
    } s;
};
typedef union vU128 vU128 API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);

union API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios) vS128 {
    vUInt32 v;
    struct {
        vUInt32 v1;
    } vs;
    struct {
        int32_t LSW;
        uint32_t d3;
        uint32_t d2;
        uint32_t MSW;
    } s;
};
typedef union vS128 vS128 API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);

union API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios) vU256 {
    vUInt32 v[2];
    struct {
        vUInt32 v2;
        vUInt32 v1;
    } vs;
    struct {
        uint32_t LSW;
        uint32_t d7;
        uint32_t d6;
        uint32_t d5;
        uint32_t d4;
        uint32_t d3;
        uint32_t d2;
        uint32_t MSW;
    } s;
};
typedef union vU256 vU256 API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);

union API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios) vS256 {
    vUInt32 v[2];
    struct {
        vUInt32 v2;
        vUInt32 v1;
    } vs;
    struct {
        int32_t LSW;
        uint32_t d7;
        uint32_t d6;
        uint32_t d5;
        uint32_t d4;
        uint32_t d3;
        uint32_t d2;
        uint32_t MSW;
    } s;
};
typedef union vS256 vS256 API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);

union API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios) vU512 {
    vUInt32 v[4];
    struct {
        vUInt32 v4;
        vUInt32 v3;
        vUInt32 v2;
        vUInt32 v1;
    } vs;
    struct {
        uint32_t LSW;
        uint32_t d15;
        uint32_t d14;
        uint32_t d13;
        uint32_t d12;
        uint32_t d11;
        uint32_t d10;
        uint32_t d9;
        uint32_t d8;
        uint32_t d7;
        uint32_t d6;
        uint32_t d5;
        uint32_t d4;
        uint32_t d3;
        uint32_t d2;
        uint32_t MSW;
    } s;
};
typedef union vU512 vU512 API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);

union API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios) vS512 {
    vUInt32 v[4];
    struct {
        vUInt32 v4;
        vUInt32 v3;
        vUInt32 v2;
        vUInt32 v1;
    } vs;
    struct {
        int32_t LSW;
        uint32_t d15;
        uint32_t d14;
        uint32_t d13;
        uint32_t d12;
        uint32_t d11;
        uint32_t d10;
        uint32_t d9;
        uint32_t d8;
        uint32_t d7;
        uint32_t d6;
        uint32_t d5;
        uint32_t d4;
        uint32_t d3;
        uint32_t d2;
        uint32_t MSW;
    } s;
};
typedef union vS512 vS512 API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);

union API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios) vU1024 {
    vUInt32 v[8];
    struct {
        vUInt32 v8;
        vUInt32 v7;
        vUInt32 v6;
        vUInt32 v5;
        vUInt32 v4;
        vUInt32 v3;
        vUInt32 v2;
        vUInt32 v1;
    } vs API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
    struct {
        uint32_t LSW;
        uint32_t d31;
        uint32_t d30;
        uint32_t d29;
        uint32_t d28;
        uint32_t d27;
        uint32_t d26;
        uint32_t d25;
        uint32_t d24;
        uint32_t d23;
        uint32_t d22;
        uint32_t d21;
        uint32_t d20;
        uint32_t d19;
        uint32_t d18;
        uint32_t d17;
        uint32_t d16;
        uint32_t d15;
        uint32_t d14;
        uint32_t d13;
        uint32_t d12;
        uint32_t d11;
        uint32_t d10;
        uint32_t d9;
        uint32_t d8;
        uint32_t d7;
        uint32_t d6;
        uint32_t d5;
        uint32_t d4;
        uint32_t d3;
        uint32_t d2;
        uint32_t MSW;
    } s;
};
typedef union vU1024 vU1024 API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);

union API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios) vS1024 {
    vUInt32 v[8];
    struct {
        vUInt32 v8;
        vUInt32 v7;
        vUInt32 v6;
        vUInt32 v5;
        vUInt32 v4;
        vUInt32 v3;
        vUInt32 v2;
        vUInt32 v1;
    } vs;
    struct {
        int32_t LSW;
        uint32_t d31;
        uint32_t d30;
        uint32_t d29;
        uint32_t d28;
        uint32_t d27;
        uint32_t d26;
        uint32_t d25;
        uint32_t d24;
        uint32_t d23;
        uint32_t d22;
        uint32_t d21;
        uint32_t d20;
        uint32_t d19;
        uint32_t d18;
        uint32_t d17;
        uint32_t d16;
        uint32_t d15;
        uint32_t d14;
        uint32_t d13;
        uint32_t d12;
        uint32_t d11;
        uint32_t d10;
        uint32_t d9;
        uint32_t d8;
        uint32_t d7;
        uint32_t d6;
        uint32_t d5;
        uint32_t d4;
        uint32_t d3;
        uint32_t d2;
        uint32_t MSW;
    } s;
};
typedef union vS1024 vS1024 API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256Divide(const vU256 * _Nonnull numerator, const vU256 * _Nonnull divisor, vU256 * _Nonnull result, vU256 * _Nullable remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256Divide(const vS256 * _Nonnull numerator, const vS256 * _Nonnull divisor, vS256 * _Nonnull result, vS256 * _Nullable remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512Divide(const vU512 * _Nonnull numerator, const vU512 * _Nonnull divisor, vU512 * _Nonnull result, vU512 * _Nullable remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512Divide(const vS512 * _Nonnull numerator, const vS512 * _Nonnull divisor, vS512 * _Nonnull result, vS512 * _Nullable remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU1024Divide(const vU1024 * _Nonnull numerator, const vU1024 * _Nonnull divisor, vU1024 * _Nonnull result, vU1024 * _Nullable remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS1024Divide(const vS1024 * _Nonnull numerator, const vS1024 * _Nonnull divisor, vS1024 * _Nonnull result, vS1024 * _Nullable remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU128FullMultiply(const vU128 * _Nonnull a, const vU128 * _Nonnull b, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS128FullMultiply(const vS128 * _Nonnull a, const vS128 * _Nonnull b, vS256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256FullMultiply(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256FullMultiply(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512FullMultiply(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512FullMultiply(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256HalfMultiply(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256HalfMultiply(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512HalfMultiply(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512HalfMultiply(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU1024HalfMultiply(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS1024HalfMultiply(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256Sub(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256Sub(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256SubS(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256SubS(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512Sub(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512Sub(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512SubS(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512SubS(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU1024Sub(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS1024Sub(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU1024SubS(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS1024SubS(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256Neg(const vU256 * _Nonnull a, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256Neg(const vS256 * _Nonnull a, vS256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512Neg(const vU512 * _Nonnull a, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512Neg(const vS512 * _Nonnull a, vS512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU1024Neg(const vU1024 * _Nonnull a, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS1024Neg(const vS1024 * _Nonnull a, vS1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256Add(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256Add(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256AddS(const vU256 * _Nonnull a, const vU256 * _Nonnull b, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256AddS(const vS256 * _Nonnull a, const vS256 * _Nonnull b, vS256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512Add(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512Add(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512AddS(const vU512 * _Nonnull a, const vU512 * _Nonnull b, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512AddS(const vS512 * _Nonnull a, const vS512 * _Nonnull b, vS512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU1024Add(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS1024Add(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU1024AddS(const vU1024 * _Nonnull a, const vU1024 * _Nonnull b, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS1024AddS(const vS1024 * _Nonnull a, const vS1024 * _Nonnull b, vS1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU256Mod(const vU256 * _Nonnull numerator, const vU256 * _Nonnull divisor, vU256 * _Nonnull remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS256Mod(const vS256 * _Nonnull numerator, const vS256 * _Nonnull divisor, vS256 * _Nonnull remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU512Mod(const vU512 * _Nonnull numerator, const vU512 * _Nonnull divisor, vU512 * _Nonnull remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS512Mod(const vS512 * _Nonnull numerator, const vS512 * _Nonnull divisor, vS512 * _Nonnull remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vU1024Mod(const vU1024 * _Nonnull numerator, const vU1024 * _Nonnull divisor, vU1024 * _Nonnull remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vS1024Mod(const vS1024 * _Nonnull numerator, const vS1024 * _Nonnull divisor, vS1024 * _Nonnull remainder) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vLL256Shift(const vU256 * _Nonnull a, uint32_t shiftAmount, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vLL512Shift(const vU512 * _Nonnull a, uint32_t shiftAmount, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vLL1024Shift(const vU1024 * _Nonnull a, uint32_t shiftAmount, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vLR256Shift(const vU256 * _Nonnull a, uint32_t shiftAmount, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vLR512Shift(const vU512 * _Nonnull a, uint32_t shiftAmount, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vLR1024Shift(const vU1024 * _Nonnull a, uint32_t shiftAmount, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vA256Shift(const vS256 * _Nonnull a, uint32_t shiftAmount, vS256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vA512Shift(const vS512 * _Nonnull a, uint32_t shiftAmount, vS512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vA1024Shift(const vS1024 * _Nonnull a, uint32_t shiftAmount, vS1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vL256Rotate(const vU256 * _Nonnull a, uint32_t rotateAmount, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vL512Rotate(const vU512 * _Nonnull a, uint32_t rotateAmount, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vL1024Rotate(const vU1024 * _Nonnull a, uint32_t rotateAmount, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vR256Rotate(const vU256 * _Nonnull a, uint32_t rotateAmount, vU256 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vR512Rotate(const vU512 * _Nonnull a, uint32_t rotateAmount, vU512 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);
extern void vR1024Rotate(const vU1024 * _Nonnull a, uint32_t rotateAmount, vU1024 * _Nonnull result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios);

#ifdef __cplusplus
}
#endif
