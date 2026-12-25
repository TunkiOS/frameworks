/* Function-like macros of <stdint.h>: the C standard's integer constant
 * macros, which give a constant the type of the matching least type
 * after promotion. */
#ifndef _SYSROOT_MACROS_STDINT_H_
#define _SYSROOT_MACROS_STDINT_H_

/* Types narrower than int promote to int, so those need no suffix. */
#define INT8_C(v) (v)
#define INT16_C(v) (v)
#define INT32_C(v) (v)
#define INT64_C(v) (v ## LL)

#define UINT8_C(v) (v)
#define UINT16_C(v) (v)
#define UINT32_C(v) (v ## U)
#define UINT64_C(v) (v ## ULL)

/* The widest types are long on these targets. */
#define INTMAX_C(v) (v ## L)
#define UINTMAX_C(v) (v ## UL)

#endif
