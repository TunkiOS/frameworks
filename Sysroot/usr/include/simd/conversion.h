/*
 * Vectors with their elements in another type: simd_float(x) has x's as
 * floats, whatever they were.
 *
 * Integers that do not fit wrap, and reals lose their fraction. The
 * _sat functions give the nearest value the type has instead, and _rte ones
 * round a real to the nearest integer, to the even one when between two.
 */
#ifndef _SYSROOT_SIMD_CONVERSION_H
#define _SYSROOT_SIMD_CONVERSION_H

#include <simd/common.h>
#include <simd/vector_types.h>

/* DO for each type there are vectors of count elements of. */
#define _SYSROOT_SIMD_FROM_32(DO, name, element, count) \
    DO(name, element, count, simd_char, char)           \
    DO(name, element, count, simd_uchar, unsigned char) \
    DO(name, element, count, simd_short, short)         \
    DO(name, element, count, simd_ushort, unsigned short)
#define _SYSROOT_SIMD_FROM_16(DO, name, element, count) \
    _SYSROOT_SIMD_FROM_32(DO, name, element, count)     \
    DO(name, element, count, simd_int, int)             \
    DO(name, element, count, simd_uint, unsigned int)
#define _SYSROOT_SIMD_FROM_8(DO, name, element, count) \
    _SYSROOT_SIMD_FROM_16(DO, name, element, count)    \
    DO(name, element, count, simd_long, simd_long1)    \
    DO(name, element, count, simd_ulong, simd_ulong1)

/* The real types are apart: they convert to integers in their own way. */
#define _SYSROOT_SIMD_FROM_REALS_16(DO, name, element, count) DO(name, element, count, simd_float, float)
#define _SYSROOT_SIMD_FROM_REALS_8(DO, name, element, count) \
    _SYSROOT_SIMD_FROM_REALS_16(DO, name, element, count)    \
    DO(name, element, count, simd_double, double)

#define _SYSROOT_SIMD_CONVERT(name, element, count, from, fromElement) \
    _SYSROOT_SIMD_VALUE name##count name(from##count x) { return __builtin_convertvector(x, name##count); }

/* A real that does not fit the integer type has no value in C, and macOS's
 * differ between machines. So that a negative one still wraps around an
 * unsigned type, as it does there, a real is first converted to the signed
 * integers of its own size, or of 64 bits for the unsigned ones of 32. */
#define _SYSROOT_SIMD_CONVERT_THROUGH(name, element, count, from, through)                       \
    _SYSROOT_SIMD_VALUE name##count name(from##count x) {                                        \
        return __builtin_convertvector(__builtin_convertvector(x, through##count), name##count); \
    }
#define _SYSROOT_SIMD_CONVERT_THROUGH_OWN(name, element, count)               \
    _SYSROOT_SIMD_CONVERT_THROUGH(name, element, count, simd_float, simd_int) \
    _SYSROOT_SIMD_CONVERT_THROUGH(name, element, count, simd_double, simd_long)
/* Unsigned integers of 64 bits have their upper half apart. */
#define _SYSROOT_SIMD_CONVERT_LONGEST(name, element, count, from)                                            \
    _SYSROOT_SIMD_VALUE name##count name(from##count x) {                                                    \
        const from##count half = 0x1p63;                                                                     \
        const simd_long##count isUpper = __builtin_convertvector(x >= half, simd_long##count);               \
        const from##count lower = simd_bitselect(x, x - half, x >= half);                                    \
        return (name##count)__builtin_convertvector(lower, simd_long##count) + ((name##count)isUpper << 63); \
    }

/* The least and greatest value of an integer type, in one that holds any. */
#define _SYSROOT_SIMD_IS_SIGNED(type) ((type)-1 < (type)1)
#define _SYSROOT_SIMD_LEAST(type) \
    (_SYSROOT_SIMD_IS_SIGNED(type) ? -((__int128)1 << (sizeof(type) * 8 - 1)) : (__int128)0)
#define _SYSROOT_SIMD_GREATEST(type) \
    (((__int128)1 << (sizeof(type) * 8 - (_SYSROOT_SIMD_IS_SIGNED(type) ? 1 : 0))) - 1)

/* From integers: kept within what both types have, then converted. */
#define _SYSROOT_SIMD_SATURATE(name, element, count, from, fromElement)                                                 \
    _SYSROOT_SIMD_VALUE name##count name##_sat(from##count x) {                                                         \
        const from##count lowest = (fromElement)(_SYSROOT_SIMD_LEAST(fromElement) > _SYSROOT_SIMD_LEAST(element)        \
                                                     ? _SYSROOT_SIMD_LEAST(fromElement)                                 \
                                                     : _SYSROOT_SIMD_LEAST(element));                                   \
        const from##count highest = (fromElement)(_SYSROOT_SIMD_GREATEST(fromElement) < _SYSROOT_SIMD_GREATEST(element) \
                                                      ? _SYSROOT_SIMD_GREATEST(fromElement)                             \
                                                      : _SYSROOT_SIMD_GREATEST(element));                               \
        return __builtin_convertvector(simd_clamp(x, lowest, highest), name##count);                                    \
    }

/* From reals. The type's greatest value may not be one of the real type's,
 * so what is past it is told by the power of two after it. A NaN gives the
 * least value. */
#define _SYSROOT_SIMD_SATURATE_REAL(name, element, count, from, fromElement)                   \
    _SYSROOT_SIMD_VALUE name##count name##_sat(from##count x) {                                \
        const from##count least = (fromElement)_SYSROOT_SIMD_LEAST(element);                   \
        const from##count past = (fromElement)(_SYSROOT_SIMD_GREATEST(element) + 1);           \
        const name##count greatest = (element)_SYSROOT_SIMD_GREATEST(element);                 \
        const name##count isPast = __builtin_convertvector(x >= past, name##count);            \
        const from##count within = simd_bitselect(simd_max(x, least), least, x >= past);       \
        return (__builtin_convertvector(within, name##count) & ~isPast) | (greatest & isPast); \
    }

/* Between types of one size, there is also rounding. What does not fit an
 * unsigned type gives the nearest value it has. */
#define _SYSROOT_SIMD_ROUND_TO_EVEN(name, element, count, from, convert) \
    _SYSROOT_SIMD_VALUE name##count name##_rte(from##count x) {          \
        return convert(__builtin_elementwise_rint(x));                   \
    }

#define _SYSROOT_SIMD_TO_INTEGER_8(name, element, count)               \
    _SYSROOT_SIMD_FROM_8(_SYSROOT_SIMD_CONVERT, name, element, count)  \
    _SYSROOT_SIMD_FROM_8(_SYSROOT_SIMD_SATURATE, name, element, count) \
    _SYSROOT_SIMD_FROM_REALS_8(_SYSROOT_SIMD_SATURATE_REAL, name, element, count)
#define _SYSROOT_SIMD_TO_INTEGER_16(name, element, count)               \
    _SYSROOT_SIMD_FROM_16(_SYSROOT_SIMD_CONVERT, name, element, count)  \
    _SYSROOT_SIMD_FROM_16(_SYSROOT_SIMD_SATURATE, name, element, count) \
    _SYSROOT_SIMD_FROM_REALS_16(_SYSROOT_SIMD_SATURATE_REAL, name, element, count)
#define _SYSROOT_SIMD_TO_INTEGER_32(name, element, count)              \
    _SYSROOT_SIMD_FROM_32(_SYSROOT_SIMD_CONVERT, name, element, count) \
    _SYSROOT_SIMD_FROM_32(_SYSROOT_SIMD_SATURATE, name, element, count)

_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_INTEGER_8, simd_char, char)
_SYSROOT_SIMD_TO_INTEGER_16(simd_char, char, 16)
_SYSROOT_SIMD_TO_INTEGER_32(simd_char, char, 32)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_INTEGER_8, simd_uchar, unsigned char)
_SYSROOT_SIMD_TO_INTEGER_16(simd_uchar, unsigned char, 16)
_SYSROOT_SIMD_TO_INTEGER_32(simd_uchar, unsigned char, 32)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_INTEGER_8, simd_short, short)
_SYSROOT_SIMD_TO_INTEGER_16(simd_short, short, 16)
_SYSROOT_SIMD_TO_INTEGER_32(simd_short, short, 32)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_INTEGER_8, simd_ushort, unsigned short)
_SYSROOT_SIMD_TO_INTEGER_16(simd_ushort, unsigned short, 16)
_SYSROOT_SIMD_TO_INTEGER_32(simd_ushort, unsigned short, 32)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_INTEGER_8, simd_int, int)
_SYSROOT_SIMD_TO_INTEGER_16(simd_int, int, 16)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_INTEGER_8, simd_uint, unsigned int)
_SYSROOT_SIMD_TO_INTEGER_16(simd_uint, unsigned int, 16)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_INTEGER_8, simd_long, simd_long1)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_INTEGER_8, simd_ulong, simd_ulong1)

/* Reals to integers. */
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT_THROUGH_OWN, simd_char, char)
_SYSROOT_SIMD_CONVERT_THROUGH(simd_char, char, 16, simd_float, simd_int)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT_THROUGH_OWN, simd_uchar, unsigned char)
_SYSROOT_SIMD_CONVERT_THROUGH(simd_uchar, unsigned char, 16, simd_float, simd_int)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT_THROUGH_OWN, simd_short, short)
_SYSROOT_SIMD_CONVERT_THROUGH(simd_short, short, 16, simd_float, simd_int)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT_THROUGH_OWN, simd_ushort, unsigned short)
_SYSROOT_SIMD_CONVERT_THROUGH(simd_ushort, unsigned short, 16, simd_float, simd_int)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT_THROUGH_OWN, simd_int, int)
_SYSROOT_SIMD_CONVERT_THROUGH(simd_int, int, 16, simd_float, simd_int)
#define _SYSROOT_SIMD_TO_UINT(name, element, count)                            \
    _SYSROOT_SIMD_CONVERT_THROUGH(name, element, count, simd_float, simd_long) \
    _SYSROOT_SIMD_CONVERT_THROUGH(name, element, count, simd_double, simd_long)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_UINT, simd_uint, unsigned int)
_SYSROOT_SIMD_VALUE simd_uint16 simd_uint(simd_float16 x) {
    simd_uint16 result;
    result.lo = simd_uint(x.lo);
    result.hi = simd_uint(x.hi);
    return result;
}
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT, simd_long, simd_long1, simd_float, float)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT, simd_long, simd_long1, simd_double, double)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT_LONGEST, simd_ulong, simd_ulong1, simd_float)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_CONVERT_LONGEST, simd_ulong, simd_ulong1, simd_double)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_ROUND_TO_EVEN, simd_int, int, simd_float, simd_int)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_ROUND_TO_EVEN, simd_uint, unsigned int, simd_float, simd_uint_sat)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_ROUND_TO_EVEN, simd_long, simd_long1, simd_double, simd_long)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_ROUND_TO_EVEN, simd_ulong, simd_ulong1, simd_double, simd_ulong_sat)

/* To reals. */
#define _SYSROOT_SIMD_TO_REAL_8(name, element, count)                 \
    _SYSROOT_SIMD_FROM_8(_SYSROOT_SIMD_CONVERT, name, element, count) \
    _SYSROOT_SIMD_FROM_REALS_8(_SYSROOT_SIMD_CONVERT, name, element, count)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_REAL_8, simd_float, float)
_SYSROOT_SIMD_FROM_16(_SYSROOT_SIMD_CONVERT, simd_float, float, 16)
_SYSROOT_SIMD_FROM_REALS_16(_SYSROOT_SIMD_CONVERT, simd_float, float, 16)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_TO_REAL_8, simd_double, double)

/* The names these had before. */
#define vector_char simd_char
#define vector_char_sat simd_char_sat
#define vector_double simd_double
#define vector_float simd_float
#define vector_int simd_int
#define vector_int_sat simd_int_sat
#define vector_long simd_long
#define vector_long_sat simd_long_sat
#define vector_short simd_short
#define vector_short_sat simd_short_sat
#define vector_uchar simd_uchar
#define vector_uchar_sat simd_uchar_sat
#define vector_uint simd_uint
#define vector_uint_sat simd_uint_sat
#define vector_ulong simd_ulong
#define vector_ulong_sat simd_ulong_sat
#define vector_ushort simd_ushort
#define vector_ushort_sat simd_ushort_sat

#endif
