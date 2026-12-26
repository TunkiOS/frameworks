/*
 * Vectors that are only aligned as one element is, for reading and writing
 * arrays and structures that hold elements without padding. There is none of
 * three: it would still take the room of four.
 */
#ifndef _SYSROOT_SIMD_PACKED_H
#define _SYSROOT_SIMD_PACKED_H

#include <simd/vector_types.h>

/* simd_packed_float4 and the shorter name packed_float4. */
#define _SYSROOT_SIMD_PACKED(name, element, count) \
    typedef __attribute__((__ext_vector_type__(count), __aligned__(sizeof(element)))) element simd_packed_##name##count;
#define _SYSROOT_SIMD_PACKED_NAMED(name, element, count) \
    _SYSROOT_SIMD_PACKED(name, element, count)           \
    typedef simd_packed_##name##count packed_##name##count;
#define _SYSROOT_SIMD_PACKED_TO8(DO, name, element) DO(name, element, 2) DO(name, element, 4) DO(name, element, 8)

_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, char, char)
_SYSROOT_SIMD_PACKED_NAMED(char, char, 16)
_SYSROOT_SIMD_PACKED_NAMED(char, char, 32)
_SYSROOT_SIMD_PACKED_NAMED(char, char, 64)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, uchar, unsigned char)
_SYSROOT_SIMD_PACKED_NAMED(uchar, unsigned char, 16)
_SYSROOT_SIMD_PACKED_NAMED(uchar, unsigned char, 32)
_SYSROOT_SIMD_PACKED_NAMED(uchar, unsigned char, 64)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, short, short)
_SYSROOT_SIMD_PACKED_NAMED(short, short, 16)
_SYSROOT_SIMD_PACKED_NAMED(short, short, 32)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, ushort, unsigned short)
_SYSROOT_SIMD_PACKED_NAMED(ushort, unsigned short, 16)
_SYSROOT_SIMD_PACKED_NAMED(ushort, unsigned short, 32)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, int, int)
_SYSROOT_SIMD_PACKED_NAMED(int, int, 16)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, uint, unsigned int)
_SYSROOT_SIMD_PACKED_NAMED(uint, unsigned int, 16)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, long, simd_long1)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, ulong, simd_ulong1)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, float, float)
_SYSROOT_SIMD_PACKED_NAMED(float, float, 16)
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED_NAMED, double, double)
/* Those of half have the long name only. */
_SYSROOT_SIMD_PACKED_TO8(_SYSROOT_SIMD_PACKED, half, _Float16)
_SYSROOT_SIMD_PACKED(half, _Float16, 16)
_SYSROOT_SIMD_PACKED(half, _Float16, 32)

#endif
