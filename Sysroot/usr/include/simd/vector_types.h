/*
 * simd's vectors: simd_float4 is four floats, of which .x, .xyz, .lo or
 * [1] name parts, and which + - * / & and the comparisons work on element by
 * element. A vector is aligned to its size, up to 16 bytes, and one of three
 * takes the room of four.
 */
#ifndef _SYSROOT_SIMD_VECTOR_TYPES_H
#define _SYSROOT_SIMD_VECTOR_TYPES_H

#include <simd/base.h>

/* One element of each kind. */
typedef char simd_char1;
typedef unsigned char simd_uchar1;
typedef short simd_short1;
typedef unsigned short simd_ushort1;
typedef int simd_int1;
typedef unsigned int simd_uint1;
typedef long simd_long1;
typedef unsigned long simd_ulong1;
typedef _Float16 simd_half1;
typedef float simd_float1;
typedef double simd_double1;

/* Vectors that fit 16 bytes have their natural alignment; larger ones are
 * told theirs. */
#define _SYSROOT_SIMD_SMALL(name, element, count) \
    typedef __attribute__((__ext_vector_type__(count))) element name##count;
#define _SYSROOT_SIMD_LARGE(name, element, count) \
    typedef __attribute__((__ext_vector_type__(count), __aligned__(16))) element name##count;

/* Each list is the counts there are of vectors with elements of that size. */
#define _SYSROOT_SIMD_VECTORS_1(name, element)             \
    _SYSROOT_SIMD_TO16(_SYSROOT_SIMD_SMALL, name, element) \
    _SYSROOT_SIMD_LARGE(name, element, 32)                 \
    _SYSROOT_SIMD_LARGE(name, element, 64)
#define _SYSROOT_SIMD_VECTORS_2(name, element)            \
    _SYSROOT_SIMD_TO8(_SYSROOT_SIMD_SMALL, name, element) \
    _SYSROOT_SIMD_LARGE(name, element, 16)                \
    _SYSROOT_SIMD_LARGE(name, element, 32)
#define _SYSROOT_SIMD_VECTORS_4(name, element) \
    _SYSROOT_SIMD_SMALL(name, element, 2)      \
    _SYSROOT_SIMD_SMALL(name, element, 3)      \
    _SYSROOT_SIMD_SMALL(name, element, 4)      \
    _SYSROOT_SIMD_LARGE(name, element, 8)      \
    _SYSROOT_SIMD_LARGE(name, element, 16)
#define _SYSROOT_SIMD_VECTORS_8(name, element) \
    _SYSROOT_SIMD_SMALL(name, element, 2)      \
    _SYSROOT_SIMD_LARGE(name, element, 3)      \
    _SYSROOT_SIMD_LARGE(name, element, 4)      \
    _SYSROOT_SIMD_LARGE(name, element, 8)

_SYSROOT_SIMD_VECTORS_1(simd_char, char)
_SYSROOT_SIMD_VECTORS_1(simd_uchar, unsigned char)
_SYSROOT_SIMD_VECTORS_2(simd_short, short)
_SYSROOT_SIMD_VECTORS_2(simd_ushort, unsigned short)
_SYSROOT_SIMD_VECTORS_2(simd_half, _Float16)
_SYSROOT_SIMD_VECTORS_4(simd_int, int)
_SYSROOT_SIMD_VECTORS_4(simd_uint, unsigned int)
_SYSROOT_SIMD_VECTORS_4(simd_float, float)
_SYSROOT_SIMD_VECTORS_8(simd_long, simd_long1)
_SYSROOT_SIMD_VECTORS_8(simd_ulong, simd_ulong1)
_SYSROOT_SIMD_VECTORS_8(simd_double, double)

/* The names these had before, up to 32 bytes of char, for every type but
 * half. */
#define _SYSROOT_SIMD_OLDER(name, element, count, older) typedef name##count older##count;
_SYSROOT_SIMD_TO32(_SYSROOT_SIMD_OLDER, simd_char, , vector_char)
_SYSROOT_SIMD_TO32(_SYSROOT_SIMD_OLDER, simd_uchar, , vector_uchar)
_SYSROOT_SIMD_TO32(_SYSROOT_SIMD_OLDER, simd_short, , vector_short)
_SYSROOT_SIMD_TO32(_SYSROOT_SIMD_OLDER, simd_ushort, , vector_ushort)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_OLDER, simd_int, , vector_int)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_OLDER, simd_uint, , vector_uint)
_SYSROOT_SIMD_TO16(_SYSROOT_SIMD_OLDER, simd_float, , vector_float)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_OLDER, simd_long, , vector_long)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_OLDER, simd_ulong, , vector_ulong)
_SYSROOT_SIMD_TO8(_SYSROOT_SIMD_OLDER, simd_double, , vector_double)
typedef simd_long1 vector_long1;
typedef simd_ulong1 vector_ulong1;

#endif
