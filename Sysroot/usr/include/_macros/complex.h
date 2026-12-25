/* Function-like macros of <complex.h>: a complex number from its two parts,
 * exact even where a part is infinite, a NaN or a negative zero. */
#ifndef _SYSROOT_MACROS_COMPLEX_H_
#define _SYSROOT_MACROS_COMPLEX_H_

#define CMPLX(__real, __imag) __builtin_complex((double)(__real), (double)(__imag))
#define CMPLXF(__real, __imag) __builtin_complex((float)(__real), (float)(__imag))
#define CMPLXL(__real, __imag) __builtin_complex((long double)(__real), (long double)(__imag))

#endif
