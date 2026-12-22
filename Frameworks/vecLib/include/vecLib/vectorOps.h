#pragma once
#include <os/availability.h>
#include <stdint.h>
#include <vecLib/vecLibTypes.h>
#include <TargetConditionals.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern int32_t vIsamax(int32_t count, const vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern int32_t vIsamin(int32_t count, const vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern int32_t vIsmax(int32_t count, const vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern int32_t vIsmin(int32_t count, const vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern float vSasum(int32_t count, const vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern float vSsum(int32_t count, const vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSaxpy(int32_t n, float alpha, const vFloat * _Nonnull x, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vScopy(int32_t n, const vFloat * _Nonnull x, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern float vSdot(int32_t n, const vFloat * _Nonnull x, const vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSnaxpy(int32_t n, int32_t m, const vFloat * _Nonnull a, const vFloat * _Nonnull x, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSndot(int32_t n, int32_t m, float * _Nonnull s, int32_t isw, const vFloat * _Nonnull x, const vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern float vSnrm2(int32_t count, const vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern float vSnorm2(int32_t count, const vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSrot(int32_t n, vFloat * _Nonnull x, vFloat * _Nonnull y, float c, float s) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSscal(int32_t n, float alpha, vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSswap(int32_t n, vFloat * _Nonnull x, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSyax(int32_t n, float alpha, const vFloat * _Nonnull x, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSzaxpy(int32_t n, float alpha, const vFloat * _Nonnull x, const vFloat * _Nonnull y, vFloat * _Nonnull z) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgemv(char forma, int32_t m, int32_t n, float alpha, const vFloat * _Nonnull a, const vFloat * _Nonnull x, float beta, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgemx(int32_t m, int32_t n, float alpha, const vFloat * _Nonnull a, const vFloat * _Nonnull x, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgemtx(int32_t m, int32_t n, float alpha, const vFloat * _Nonnull a, const vFloat * _Nonnull x, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgeadd(int32_t height, int32_t width, const vFloat * _Nonnull a, char forma, const vFloat * _Nonnull b, char formb, vFloat * _Nonnull c) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgesub(int32_t height, int32_t width, const vFloat * _Nonnull a, char forma, const vFloat * _Nonnull b, char formb, vFloat * _Nonnull c) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgemul(int32_t l, int32_t m, int32_t n, const vFloat * _Nonnull a, char forma, const vFloat * _Nonnull b, char formb, vFloat * _Nonnull matrix) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgemm(int32_t l, int32_t m, int32_t n, const vFloat * _Nonnull a, char forma, const vFloat * _Nonnull b, char formb, vFloat * _Nonnull c, float alpha, float beta, vFloat * _Nonnull matrix) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgetmi(int32_t size, vFloat * _Nonnull x) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgetmo(int32_t height, int32_t width, const vFloat * _Nonnull x, vFloat * _Nonnull y) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);
extern void vSgevv(int32_t l, int32_t n, const vFloat * _Nonnull A, const vFloat * _Nonnull B, vFloat * _Nonnull M) API_DEPRECATED("No longer supported.", macos(10.0, 10.14)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
