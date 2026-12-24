// What the sources of vecLib share. They don't see the public headers, whose opaque types would have to be cast at every use: the
// tests call each function through those headers instead, which is where a wrong signature shows.
#ifndef VECLIB_INTERNAL_H
#define VECLIB_INTERNAL_H

#include <stddef.h>

// Gives a function the name that programs link to, and exports it.
#define EXPORTED_AS(name) __asm__("_" #name) __attribute__((visibility("default"), used))

typedef unsigned long vDSP_Length;
typedef long vDSP_Stride;

typedef struct DSPComplex { float real, imag; } DSPComplex;
typedef struct DSPSplitComplex { float *realp, *imagp; } DSPSplitComplex;
typedef struct DSPDoubleComplex { double real, imag; } DSPDoubleComplex;
typedef struct DSPDoubleSplitComplex { double *realp, *imagp; } DSPDoubleSplitComplex;

#endif
