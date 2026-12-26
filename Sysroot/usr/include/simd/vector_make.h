/*
 * Vectors from parts. simd_make_float4 takes one element, one vector or
 * parts of four elements in all, in order. From fewer, the rest is zero; from
 * a longer vector, it takes the first four.
 *
 * With _undef in the name, nothing is said of the rest. Here it is zero
 * there, too.
 */
#ifndef _SYSROOT_SIMD_VECTOR_MAKE_H
#define _SYSROOT_SIMD_VECTOR_MAKE_H

#include <simd/vector_types.h>

/* A vector of count from a shorter one, which becomes the part named. */
#define _SYSROOT_SIMD_LENGTHEN(kind, count, from, part)                                  \
    _SYSROOT_SIMD_VALUE simd_##kind##count simd_make_##kind##count(from part_) {         \
        simd_##kind##count result = 0;                                                   \
        result.part = part_;                                                             \
        return result;                                                                   \
    }                                                                                    \
    _SYSROOT_SIMD_VALUE simd_##kind##count simd_make_##kind##count##_undef(from part_) { \
        return simd_make_##kind##count(part_);                                           \
    }
/* And from the same or a longer one. */
#define _SYSROOT_SIMD_SHORTEN(kind, count, from, part) \
    _SYSROOT_SIMD_VALUE simd_##kind##count simd_make_##kind##count(simd_##kind##from whole) { return whole part; }

/* Every type has vectors of 2, 3, 4 and 8. */
#define _SYSROOT_SIMD_MAKE_TO8(kind, element)                                                            \
    _SYSROOT_SIMD_LENGTHEN(kind, 2, element, x)                                                          \
    _SYSROOT_SIMD_VALUE simd_##kind##2 simd_make_##kind##2(element x, element y) {                       \
        return (simd_##kind##2){ x, y };                                                                 \
    }                                                                                                    \
    _SYSROOT_SIMD_SHORTEN(kind, 2, 2, )                                                                  \
    _SYSROOT_SIMD_SHORTEN(kind, 2, 3, .xy)                                                               \
    _SYSROOT_SIMD_SHORTEN(kind, 2, 4, .xy)                                                               \
    _SYSROOT_SIMD_SHORTEN(kind, 2, 8, .lo.lo)                                                            \
    _SYSROOT_SIMD_LENGTHEN(kind, 3, element, x)                                                          \
    _SYSROOT_SIMD_LENGTHEN(kind, 3, simd_##kind##2, xy)                                                  \
    _SYSROOT_SIMD_VALUE simd_##kind##3 simd_make_##kind##3(element x, element y, element z) {            \
        return (simd_##kind##3){ x, y, z };                                                              \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE simd_##kind##3 simd_make_##kind##3(element x, simd_##kind##2 yz) {               \
        return (simd_##kind##3){ x, yz.x, yz.y };                                                        \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE simd_##kind##3 simd_make_##kind##3(simd_##kind##2 xy, element z) {               \
        return (simd_##kind##3){ xy.x, xy.y, z };                                                        \
    }                                                                                                    \
    _SYSROOT_SIMD_SHORTEN(kind, 3, 3, )                                                                  \
    _SYSROOT_SIMD_SHORTEN(kind, 3, 4, .xyz)                                                              \
    _SYSROOT_SIMD_SHORTEN(kind, 3, 8, .lo.xyz)                                                           \
    _SYSROOT_SIMD_LENGTHEN(kind, 4, element, x)                                                          \
    _SYSROOT_SIMD_LENGTHEN(kind, 4, simd_##kind##2, xy)                                                  \
    _SYSROOT_SIMD_LENGTHEN(kind, 4, simd_##kind##3, xyz)                                                 \
    _SYSROOT_SIMD_VALUE simd_##kind##4 simd_make_##kind##4(element x, element y, element z, element w) { \
        return (simd_##kind##4){ x, y, z, w };                                                           \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE simd_##kind##4 simd_make_##kind##4(element x, element y, simd_##kind##2 zw) {    \
        return (simd_##kind##4){ x, y, zw.x, zw.y };                                                     \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE simd_##kind##4 simd_make_##kind##4(element x, simd_##kind##2 yz, element w) {    \
        return (simd_##kind##4){ x, yz.x, yz.y, w };                                                     \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE simd_##kind##4 simd_make_##kind##4(simd_##kind##2 xy, element z, element w) {    \
        return (simd_##kind##4){ xy.x, xy.y, z, w };                                                     \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE simd_##kind##4 simd_make_##kind##4(element x, simd_##kind##3 yzw) {              \
        return (simd_##kind##4){ x, yzw.x, yzw.y, yzw.z };                                               \
    }                                                                                                    \
    _SYSROOT_SIMD_VALUE simd_##kind##4 simd_make_##kind##4(simd_##kind##3 xyz, element w) {              \
        return (simd_##kind##4){ xyz.x, xyz.y, xyz.z, w };                                               \
    }                                                                                                    \
    _SYSROOT_SIMD_HALVES(kind, 4, 2)                                                                     \
    _SYSROOT_SIMD_SHORTEN(kind, 4, 4, )                                                                  \
    _SYSROOT_SIMD_SHORTEN(kind, 4, 8, .lo)                                                               \
    _SYSROOT_SIMD_LENGTHEN(kind, 8, element, s0)                                                         \
    _SYSROOT_SIMD_LENGTHEN(kind, 8, simd_##kind##2, s01)                                                 \
    _SYSROOT_SIMD_LENGTHEN(kind, 8, simd_##kind##3, s012)                                                \
    _SYSROOT_SIMD_LENGTHEN(kind, 8, simd_##kind##4, lo)                                                  \
    _SYSROOT_SIMD_HALVES(kind, 8, 4)                                                                     \
    _SYSROOT_SIMD_SHORTEN(kind, 8, 8, )

/* From a lower and an upper half. */
#define _SYSROOT_SIMD_HALVES(kind, count, from)                                                                     \
    _SYSROOT_SIMD_VALUE simd_##kind##count simd_make_##kind##count(simd_##kind##from low, simd_##kind##from high) { \
        simd_##kind##count result;                                                                                  \
        result.lo = low;                                                                                            \
        result.hi = high;                                                                                           \
        return result;                                                                                              \
    }

/* Those of 16, 32 and 64 elements, each with what the shorter ones need to
 * be made from it. A longer one is made of its lower half. */
#define _SYSROOT_SIMD_MAKE_LONGER(kind, element, count, half)                                                          \
    _SYSROOT_SIMD_SHORTEN(kind, count, count, )                                                                        \
    _SYSROOT_SIMD_HALVES(kind, count, half)                                                                            \
    _SYSROOT_SIMD_LENGTHEN(kind, count, simd_##kind##half, lo)                                                         \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, count, half, element)                                                              \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, count, half, simd_##kind##2)                                                       \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, count, half, simd_##kind##3)                                                       \
    _SYSROOT_SIMD_VALUE simd_##kind##2 simd_make_##kind##2(simd_##kind##count x) { return simd_make_##kind##2(x.lo); } \
    _SYSROOT_SIMD_VALUE simd_##kind##3 simd_make_##kind##3(simd_##kind##count x) { return simd_make_##kind##3(x.lo); } \
    _SYSROOT_SIMD_VALUE simd_##kind##4 simd_make_##kind##4(simd_##kind##count x) { return simd_make_##kind##4(x.lo); } \
    _SYSROOT_SIMD_VALUE simd_##kind##8 simd_make_##kind##8(simd_##kind##count x) { return simd_make_##kind##8(x.lo); }
#define _SYSROOT_SIMD_LENGTHEN_BY(kind, count, half, from)                           \
    _SYSROOT_SIMD_VALUE simd_##kind##count simd_make_##kind##count(from x) {         \
        return simd_make_##kind##count(simd_make_##kind##half(x));                   \
    }                                                                                \
    _SYSROOT_SIMD_VALUE simd_##kind##count simd_make_##kind##count##_undef(from x) { \
        return simd_make_##kind##count(x);                                           \
    }
#define _SYSROOT_SIMD_MAKE_16(kind, element)        \
    _SYSROOT_SIMD_MAKE_LONGER(kind, element, 16, 8) \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, 16, 8, simd_##kind##4)
#define _SYSROOT_SIMD_MAKE_32(kind, element)                \
    _SYSROOT_SIMD_MAKE_LONGER(kind, element, 32, 16)        \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, 32, 16, simd_##kind##4) \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, 32, 16, simd_##kind##8) \
    _SYSROOT_SIMD_SHORTEN(kind, 16, 32, .lo)
#define _SYSROOT_SIMD_MAKE_64(kind, element)                 \
    _SYSROOT_SIMD_MAKE_LONGER(kind, element, 64, 32)         \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, 64, 32, simd_##kind##4)  \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, 64, 32, simd_##kind##8)  \
    _SYSROOT_SIMD_LENGTHEN_BY(kind, 64, 32, simd_##kind##16) \
    _SYSROOT_SIMD_SHORTEN(kind, 16, 64, .lo.lo)              \
    _SYSROOT_SIMD_SHORTEN(kind, 32, 64, .lo)

_SYSROOT_SIMD_MAKE_TO8(char, char)
_SYSROOT_SIMD_MAKE_16(char, char)
_SYSROOT_SIMD_MAKE_32(char, char)
_SYSROOT_SIMD_MAKE_64(char, char)
_SYSROOT_SIMD_MAKE_TO8(uchar, unsigned char)
_SYSROOT_SIMD_MAKE_16(uchar, unsigned char)
_SYSROOT_SIMD_MAKE_32(uchar, unsigned char)
_SYSROOT_SIMD_MAKE_64(uchar, unsigned char)
_SYSROOT_SIMD_MAKE_TO8(short, short)
_SYSROOT_SIMD_MAKE_16(short, short)
_SYSROOT_SIMD_MAKE_32(short, short)
_SYSROOT_SIMD_MAKE_TO8(ushort, unsigned short)
_SYSROOT_SIMD_MAKE_16(ushort, unsigned short)
_SYSROOT_SIMD_MAKE_32(ushort, unsigned short)
_SYSROOT_SIMD_MAKE_TO8(int, int)
_SYSROOT_SIMD_MAKE_16(int, int)
_SYSROOT_SIMD_MAKE_TO8(uint, unsigned int)
_SYSROOT_SIMD_MAKE_16(uint, unsigned int)
_SYSROOT_SIMD_MAKE_TO8(long, simd_long1)
_SYSROOT_SIMD_MAKE_TO8(ulong, simd_ulong1)
_SYSROOT_SIMD_MAKE_TO8(float, float)
_SYSROOT_SIMD_MAKE_16(float, float)
_SYSROOT_SIMD_MAKE_TO8(double, double)

#endif
