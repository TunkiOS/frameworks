// vDSP and vForce: counting clips, indexed lookups, sliding maxima, sorting by index, and the complex operations
// that take or give one value. Written against the public headers, in both precisions.

#include <vecLib/vDSP.h>
#include <vecLib/vForce.h>

#include <math.h>
#include <stdlib.h>

#define EXPORT __attribute__((visibility("default")))

#define MORE(type, suffix, split) \
    /* The least magnitude and where it is, counted in elements of A. */ \
    EXPORT void vDSP_minmgvi##suffix(const type *A, vDSP_Stride IA, type *C, vDSP_Length *I, vDSP_Length N) { \
        type best = INFINITY; vDSP_Length at = 0; \
        for (vDSP_Length n = 0; n < N; n++) { \
            type magnitude = A[n * IA] < 0 ? -A[n * IA] : A[n * IA]; \
            if (magnitude < best) { best = magnitude; at = n * IA; } \
        } \
        *C = best; *I = at; \
    } \
    /* The mean of each element times its own magnitude. */ \
    EXPORT void vDSP_mvessq##suffix(const type *A, vDSP_Stride IA, type *C, vDSP_Length N) { \
        double sum = 0; \
        for (vDSP_Length n = 0; n < N; n++) { double a = A[n * IA]; sum += a < 0 ? -a * a : a * a; } \
        *C = (type)(sum / N); \
    } \
    /* A running average: C held the average of B values and takes A in as one more. */ \
    EXPORT void vDSP_vavlin##suffix(const type *A, vDSP_Stride IA, const type *B, type *C, vDSP_Stride IC, vDSP_Length N) { \
        type b = *B; \
        for (vDSP_Length n = 0; n < N; n++) C[n * IC] = (C[n * IC] * b + A[n * IA]) / (b + 1); \
    } \
    /* Clipped to B..C, with the numbers of elements that were below and above. */ \
    EXPORT void vDSP_vclipc##suffix(const type *A, vDSP_Stride IA, const type *B, const type *C, type *D, vDSP_Stride ID, \
                                    vDSP_Length N, vDSP_Length *NLow, vDSP_Length *NHigh) { \
        vDSP_Length low = 0, high = 0; \
        for (vDSP_Length n = 0; n < N; n++) { \
            type a = A[n * IA]; \
            if (a < *B) { a = *B; low++; } else if (a > *C) { a = *C; high++; } \
            D[n * ID] = a; \
        } \
        *NLow = low; *NHigh = high; \
    } \
    /* The elements of A that B names, each index cut to a whole number. */ \
    EXPORT void vDSP_vindex##suffix(const type *A, const type *B, vDSP_Stride IB, type *C, vDSP_Stride IC, vDSP_Length N) { \
        for (vDSP_Length n = 0; n < N; n++) C[n * IC] = A[(vDSP_Length)B[n * IB]]; \
    } \
    /* The greatest of each run of WindowLength elements. */ \
    EXPORT void vDSP_vswmax##suffix(const type *A, vDSP_Stride IA, type *C, vDSP_Stride IC, vDSP_Length N, vDSP_Length WindowLength) { \
        for (vDSP_Length n = 0; n < N; n++) { \
            type best = A[n * IA]; \
            for (vDSP_Length p = 1; p < WindowLength; p++) if (A[(n + p) * IA] > best) best = A[(n + p) * IA]; \
            C[n * IC] = best; \
        } \
    } \
    /* Orders the indices in I by the elements of C they name; equal elements keep their order. */ \
    EXPORT void vDSP_vsorti##suffix(const type *C, vDSP_Length *I, vDSP_Length *Temporary, vDSP_Length N, int Order) { \
        for (vDSP_Length n = 1; n < N; n++) { \
            vDSP_Length moving = I[n], at = n; \
            while (at > 0 && (Order >= 0 ? C[I[at - 1]] > C[moving] : C[I[at - 1]] < C[moving])) { I[at] = I[at - 1]; at--; } \
            I[at] = moving; \
        } \
    } \
    /* Adds I times a ramp to O; Start moves on to where the ramp stopped. */ \
    EXPORT void vDSP_vrampmuladd##suffix(const type *I, vDSP_Stride IS, type *Start, const type *Step, type *O, vDSP_Stride OS, \
                                         vDSP_Length N) { \
        type start = *Start, step = *Step; \
        for (vDSP_Length n = 0; n < N; n++) O[n * OS] += I[n * IS] * (start + (type)n * step); \
        *Start = start + (type)N * step; \
    } \
    EXPORT void vDSP_zdotpr##suffix(const split *A, vDSP_Stride IA, const split *B, vDSP_Stride IB, const split *C, vDSP_Length N) { \
        double re = 0, im = 0; \
        for (vDSP_Length n = 0; n < N; n++) { \
            double ar = A->realp[n * IA], ai = A->imagp[n * IA], br = B->realp[n * IB], bi = B->imagp[n * IB]; \
            re += ar * br - ai * bi; im += ar * bi + ai * br; \
        } \
        *C->realp = (type)re; *C->imagp = (type)im; \
    } \
    /* The dot product with A conjugated. */ \
    EXPORT void vDSP_zidotpr##suffix(const split *A, vDSP_Stride IA, const split *B, vDSP_Stride IB, const split *C, vDSP_Length N) { \
        double re = 0, im = 0; \
        for (vDSP_Length n = 0; n < N; n++) { \
            double ar = A->realp[n * IA], ai = A->imagp[n * IA], br = B->realp[n * IB], bi = B->imagp[n * IB]; \
            re += ar * br + ai * bi; im += ar * bi - ai * br; \
        } \
        *C->realp = (type)re; *C->imagp = (type)im; \
    } \
    EXPORT void vDSP_zrvadd##suffix(const split *A, vDSP_Stride IA, const type *B, vDSP_Stride IB, const split *C, vDSP_Stride IC, \
                                    vDSP_Length N) { \
        for (vDSP_Length n = 0; n < N; n++) { \
            type re = A->realp[n * IA] + B[n * IB], im = A->imagp[n * IA]; \
            C->realp[n * IC] = re; C->imagp[n * IC] = im; \
        } \
    } \
    EXPORT void vDSP_zrvsub##suffix(const split *A, vDSP_Stride IA, const type *B, vDSP_Stride IB, const split *C, vDSP_Stride IC, \
                                    vDSP_Length N) { \
        for (vDSP_Length n = 0; n < N; n++) { \
            type re = A->realp[n * IA] - B[n * IB], im = A->imagp[n * IA]; \
            C->realp[n * IC] = re; C->imagp[n * IC] = im; \
        } \
    } \
    /* B times the conjugate of A. */ \
    EXPORT void vDSP_zvcmul##suffix(const split *A, vDSP_Stride IA, const split *B, vDSP_Stride IB, const split *C, vDSP_Stride IC, \
                                    vDSP_Length N) { \
        for (vDSP_Length n = 0; n < N; n++) { \
            type ar = A->realp[n * IA], ai = A->imagp[n * IA], br = B->realp[n * IB], bi = B->imagp[n * IB]; \
            C->realp[n * IC] = ar * br + ai * bi; C->imagp[n * IC] = ar * bi - ai * br; \
        } \
    } \
    EXPORT void vDSP_zvneg##suffix(const split *A, vDSP_Stride IA, const split *C, vDSP_Stride IC, vDSP_Length N) { \
        for (vDSP_Length n = 0; n < N; n++) { \
            type re = -A->realp[n * IA], im = -A->imagp[n * IA]; \
            C->realp[n * IC] = re; C->imagp[n * IC] = im; \
        } \
    } \
    /* Every element times the one complex value B. */ \
    EXPORT void vDSP_zvzsml##suffix(const split *A, vDSP_Stride IA, const split *B, const split *C, vDSP_Stride IC, vDSP_Length N) { \
        type br = *B->realp, bi = *B->imagp; \
        for (vDSP_Length n = 0; n < N; n++) { \
            type ar = A->realp[n * IA], ai = A->imagp[n * IA]; \
            C->realp[n * IC] = ar * br - ai * bi; C->imagp[n * IC] = ar * bi + ai * br; \
        } \
    } \
    EXPORT void vDSP_zvfill##suffix(const split *A, const split *C, vDSP_Stride IC, vDSP_Length N) { \
        type re = *A->realp, im = *A->imagp; \
        for (vDSP_Length n = 0; n < N; n++) { C->realp[n * IC] = re; C->imagp[n * IC] = im; } \
    }

MORE(float, , DSPSplitComplex)
MORE(double, D, DSPDoubleSplitComplex)

// The point on the unit circle at each angle: the cosine is the real part.
EXPORT void vvcosisin(__double_complex_t *C, const double *x, const int *n) {
    for (int i = 0; i < *n; i++) { double angle = x[i]; C[i] = __builtin_complex(cos(angle), sin(angle)); }
}
EXPORT void vvcosisinf(__float_complex_t *C, const float *x, const int *n) {
    for (int i = 0; i < *n; i++) { float angle = x[i]; C[i] = __builtin_complex(cosf(angle), sinf(angle)); }
}
