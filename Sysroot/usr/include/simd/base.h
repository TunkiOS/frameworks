/*
 * What simd's headers are written with: how a function is declared, and the
 * lists of vector types that most functions are repeated for.
 *
 * simd's functions are overloads of one name for many types. Each is written
 * here once, as a macro that defines it for one type, and a list applies the
 * macro to every type it is for.
 */
#ifndef _SYSROOT_SIMD_BASE_H
#define _SYSROOT_SIMD_BASE_H

/* The compiler has the vector types and operators all of this needs. */
#define SIMD_COMPILER_HAS_REQUIRED_FEATURES 1

/* The library's version, by the name programs ask for one with and by that
 * of the newest there is. */
#define SIMD_LIBRARY_VERSION 6
#define SIMD_CURRENT_LIBRARY_VERSION 6

/* What a comparison of whole vectors or matrices gives. */
#ifdef __cplusplus
typedef bool simd_bool;
#else
typedef _Bool simd_bool;
#endif

/* A function that is compiled into its caller, one of several of its name.
 * _VALUE is one that only looks at its arguments, _PLACE one that reads or
 * writes through a pointer. */
#define _SYSROOT_SIMD_PLACE \
    static __inline__ __attribute__((__always_inline__, __nodebug__, __overloadable__))
#define _SYSROOT_SIMD_VALUE \
    static __inline__ __attribute__((__always_inline__, __const__, __nodebug__, __overloadable__))

/*
 * The lists. DO gets the vector type's name without its count, the type of
 * an element, the count, and then what else the list was given.
 */
#define _SYSROOT_SIMD_TO8(DO, name, element, ...)                           \
    DO(name, element, 2, ##__VA_ARGS__) DO(name, element, 3, ##__VA_ARGS__) \
    DO(name, element, 4, ##__VA_ARGS__) DO(name, element, 8, ##__VA_ARGS__)
#define _SYSROOT_SIMD_TO16(DO, name, element, ...)      \
    _SYSROOT_SIMD_TO8(DO, name, element, ##__VA_ARGS__) \
    DO(name, element, 16, ##__VA_ARGS__)
#define _SYSROOT_SIMD_TO32(DO, name, element, ...)       \
    _SYSROOT_SIMD_TO16(DO, name, element, ##__VA_ARGS__) \
    DO(name, element, 32, ##__VA_ARGS__)
#define _SYSROOT_SIMD_TO64(DO, name, element, ...)       \
    _SYSROOT_SIMD_TO32(DO, name, element, ##__VA_ARGS__) \
    DO(name, element, 64, ##__VA_ARGS__)

#define _SYSROOT_SIMD_SIGNED(DO, ...)                        \
    _SYSROOT_SIMD_TO64(DO, simd_char, char, ##__VA_ARGS__)   \
    _SYSROOT_SIMD_TO32(DO, simd_short, short, ##__VA_ARGS__) \
    _SYSROOT_SIMD_TO16(DO, simd_int, int, ##__VA_ARGS__)     \
    _SYSROOT_SIMD_TO8(DO, simd_long, simd_long1, ##__VA_ARGS__)
#define _SYSROOT_SIMD_UNSIGNED(DO, ...)                                \
    _SYSROOT_SIMD_TO64(DO, simd_uchar, unsigned char, ##__VA_ARGS__)   \
    _SYSROOT_SIMD_TO32(DO, simd_ushort, unsigned short, ##__VA_ARGS__) \
    _SYSROOT_SIMD_TO16(DO, simd_uint, unsigned int, ##__VA_ARGS__)     \
    _SYSROOT_SIMD_TO8(DO, simd_ulong, simd_ulong1, ##__VA_ARGS__)
#define _SYSROOT_SIMD_INTEGERS(DO, ...)     \
    _SYSROOT_SIMD_SIGNED(DO, ##__VA_ARGS__) \
    _SYSROOT_SIMD_UNSIGNED(DO, ##__VA_ARGS__)

/* The real types. DO also gets the integers a comparison of them gives. */
#define _SYSROOT_SIMD_REALS(DO, ...)                                   \
    _SYSROOT_SIMD_TO16(DO, simd_float, float, simd_int, ##__VA_ARGS__) \
    _SYSROOT_SIMD_TO8(DO, simd_double, double, simd_long, ##__VA_ARGS__)

#endif
