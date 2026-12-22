// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

int32_t vIsamax(int32_t count, const vFloat * _Nonnull x) { Stop(__func__); }
int32_t vIsamin(int32_t count, const vFloat * _Nonnull x) { Stop(__func__); }
int32_t vIsmax(int32_t count, const vFloat * _Nonnull x) { Stop(__func__); }
int32_t vIsmin(int32_t count, const vFloat * _Nonnull x) { Stop(__func__); }
float vSasum(int32_t count, const vFloat * _Nonnull x) { Stop(__func__); }
void vSaxpy(int32_t n, float alpha, const vFloat * _Nonnull x, vFloat * _Nonnull y) { Stop(__func__); }
void vScopy(int32_t n, const vFloat * _Nonnull x, vFloat * _Nonnull y) { Stop(__func__); }
float vSdot(int32_t n, const vFloat * _Nonnull x, const vFloat * _Nonnull y) { Stop(__func__); }
void vSgeadd(int32_t height, int32_t width, const vFloat * _Nonnull a, char forma, const vFloat * _Nonnull b, char formb, vFloat * _Nonnull c) { Stop(__func__); }
void vSgemm(int32_t l, int32_t m, int32_t n, const vFloat * _Nonnull a, char forma, const vFloat * _Nonnull b, char formb, vFloat * _Nonnull c, float alpha, float beta, vFloat * _Nonnull matrix) { Stop(__func__); }
void vSgemtx(int32_t m, int32_t n, float alpha, const vFloat * _Nonnull a, const vFloat * _Nonnull x, vFloat * _Nonnull y) { Stop(__func__); }
void vSgemul(int32_t l, int32_t m, int32_t n, const vFloat * _Nonnull a, char forma, const vFloat * _Nonnull b, char formb, vFloat * _Nonnull matrix) { Stop(__func__); }
void vSgemv(char forma, int32_t m, int32_t n, float alpha, const vFloat * _Nonnull a, const vFloat * _Nonnull x, float beta, vFloat * _Nonnull y) { Stop(__func__); }
void vSgemx(int32_t m, int32_t n, float alpha, const vFloat * _Nonnull a, const vFloat * _Nonnull x, vFloat * _Nonnull y) { Stop(__func__); }
void vSgesub(int32_t height, int32_t width, const vFloat * _Nonnull a, char forma, const vFloat * _Nonnull b, char formb, vFloat * _Nonnull c) { Stop(__func__); }
void vSgetmi(int32_t size, vFloat * _Nonnull x) { Stop(__func__); }
void vSgetmo(int32_t height, int32_t width, const vFloat * _Nonnull x, vFloat * _Nonnull y) { Stop(__func__); }
void vSgevv(int32_t l, int32_t n, const vFloat * _Nonnull A, const vFloat * _Nonnull B, vFloat * _Nonnull M) { Stop(__func__); }
void vSnaxpy(int32_t n, int32_t m, const vFloat * _Nonnull a, const vFloat * _Nonnull x, vFloat * _Nonnull y) { Stop(__func__); }
void vSndot(int32_t n, int32_t m, float * _Nonnull s, int32_t isw, const vFloat * _Nonnull x, const vFloat * _Nonnull y) { Stop(__func__); }
float vSnorm2(int32_t count, const vFloat * _Nonnull x) { Stop(__func__); }
float vSnrm2(int32_t count, const vFloat * _Nonnull x) { Stop(__func__); }
void vSrot(int32_t n, vFloat * _Nonnull x, vFloat * _Nonnull y, float c, float s) { Stop(__func__); }
void vSscal(int32_t n, float alpha, vFloat * _Nonnull x) { Stop(__func__); }
float vSsum(int32_t count, const vFloat * _Nonnull x) { Stop(__func__); }
void vSswap(int32_t n, vFloat * _Nonnull x, vFloat * _Nonnull y) { Stop(__func__); }
void vSyax(int32_t n, float alpha, const vFloat * _Nonnull x, vFloat * _Nonnull y) { Stop(__func__); }
void vSzaxpy(int32_t n, float alpha, const vFloat * _Nonnull x, const vFloat * _Nonnull y, vFloat * _Nonnull z) { Stop(__func__); }
