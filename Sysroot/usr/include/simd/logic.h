/*
 * Tests of what a comparison of vectors gives, and choosing by it.
 * A comparison gives an integer for each element, of the element's size: all
 * bits set where it is true and none where it is not.
 */
#ifndef _SYSROOT_SIMD_LOGIC_H
#define _SYSROOT_SIMD_LOGIC_H

#include <simd/vector_types.h>

/* Whether any, or every, element of an integer vector has its highest bit
 * set. */
#define _SYSROOT_SIMD_TRUTH(name, element, count, signedName)  \
    _SYSROOT_SIMD_VALUE simd_bool simd_any(name##count x) {    \
        return __builtin_reduce_or((signedName##count)x) < 0;  \
    }                                                          \
    _SYSROOT_SIMD_VALUE simd_bool simd_all(name##count x) {    \
        return __builtin_reduce_and((signedName##count)x) < 0; \
    }
_SYSROOT_SIMD_TO64(_SYSROOT_SIMD_TRUTH, simd_char, char, simd_char)
_SYSROOT_SIMD_TO64(_SYSROOT_SIMD_TRUTH, simd_uchar, unsigned char, simd_char)
_SYSROOT_SIMD_TO32(_SYSROOT_SIMD_TRUTH, simd_short, short, simd_short)
_SYSROOT_SIMD_TO32(_SYSROOT_SIMD_TRUTH, simd_ushort, unsigned short, simd_short)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_TRUTH, simd_int, int, simd_int)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_TRUTH, simd_uint, unsigned int, simd_int)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TRUTH, simd_long, simd_long1, simd_long)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TRUTH, simd_ulong, simd_ulong1, simd_long)

/* Bit by bit, y where the mask's bit is set and x where it is clear. */
#define _SYSROOT_SIMD_BITSELECT(name, element, count, maskName)                                          \
    _SYSROOT_SIMD_VALUE name##count simd_bitselect(name##count x, name##count y, maskName##count mask) { \
        const maskName##count clear = (maskName##count)x, set = (maskName##count)y;                      \
        return (name##count)(clear ^ ((clear ^ set) & mask));                                            \
    }
_SYSROOT_SIMD_TO64(_SYSROOT_SIMD_BITSELECT, simd_char, char, simd_char)
_SYSROOT_SIMD_TO64(_SYSROOT_SIMD_BITSELECT, simd_uchar, unsigned char, simd_char)
_SYSROOT_SIMD_TO32(_SYSROOT_SIMD_BITSELECT, simd_short, short, simd_short)
_SYSROOT_SIMD_TO32(_SYSROOT_SIMD_BITSELECT, simd_ushort, unsigned short, simd_short)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_BITSELECT, simd_int, int, simd_int)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_BITSELECT, simd_uint, unsigned int, simd_int)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_BITSELECT, simd_long, simd_long1, simd_long)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_BITSELECT, simd_ulong, simd_ulong1, simd_long)
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_BITSELECT)

/* Element by element, y where the mask's highest bit is set and x where it
 * is clear. */
#define _SYSROOT_SIMD_SELECT(name, element, count, maskName)                                          \
    _SYSROOT_SIMD_VALUE name##count simd_select(name##count x, name##count y, maskName##count mask) { \
        return simd_bitselect(x, y, mask < 0);                                                        \
    }
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_SELECT)

/* The names these had before. */
#define vector_all simd_all
#define vector_any simd_any
#define vector_bitselect simd_bitselect
#define vector_select simd_select

#endif
