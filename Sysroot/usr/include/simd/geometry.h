/* Vectors as points and directions. */
#ifndef _SYSROOT_SIMD_GEOMETRY_H
#define _SYSROOT_SIMD_GEOMETRY_H

#include <simd/common.h>
#include <simd/extern.h>
#include <simd/vector_types.h>

/*
 * dot                 the sum of the products of matching elements
 * length, length_squared, norm_one, norm_inf
 *                     the Euclidean length, its square, the sum of the
 *                     absolute values and the largest of them
 * distance, distance_squared
 *                     the length, and its square, of x - y
 * normalize           x at length 1
 * project             the part of x along y
 * The fast and precise forms are the same here.
 */
#define _SYSROOT_SIMD_GEOMETRY(name, element, count, ...)                                                                  \
    _SYSROOT_SIMD_VALUE element simd_dot(name##count x, name##count y) { return simd_reduce_add(x * y); }                  \
    _SYSROOT_SIMD_VALUE element simd_length_squared(name##count x) { return simd_dot(x, x); }                              \
    _SYSROOT_SIMD_VALUE element simd_norm_one(name##count x) { return simd_reduce_add(simd_abs(x)); }                      \
    _SYSROOT_SIMD_VALUE element simd_norm_inf(name##count x) { return simd_reduce_max(simd_abs(x)); }                      \
    _SYSROOT_SIMD_VALUE element simd_precise_length(name##count x) {                                                       \
        return __builtin_elementwise_sqrt(simd_length_squared(x));                                                         \
    }                                                                                                                      \
    _SYSROOT_SIMD_VALUE element simd_fast_length(name##count x) { return simd_precise_length(x); }                         \
    _SYSROOT_SIMD_VALUE element simd_length(name##count x) { return simd_precise_length(x); }                              \
    _SYSROOT_SIMD_VALUE element simd_distance_squared(name##count x, name##count y) {                                      \
        return simd_length_squared(x - y);                                                                                 \
    }                                                                                                                      \
    _SYSROOT_SIMD_VALUE element simd_precise_distance(name##count x, name##count y) {                                      \
        return simd_precise_length(x - y);                                                                                 \
    }                                                                                                                      \
    _SYSROOT_SIMD_VALUE element simd_fast_distance(name##count x, name##count y) { return simd_precise_length(x - y); }    \
    _SYSROOT_SIMD_VALUE element simd_distance(name##count x, name##count y) { return simd_precise_length(x - y); }         \
    _SYSROOT_SIMD_VALUE name##count simd_precise_normalize(name##count x) {                                                \
        return x * simd_precise_rsqrt(simd_length_squared(x));                                                             \
    }                                                                                                                      \
    _SYSROOT_SIMD_VALUE name##count simd_fast_normalize(name##count x) { return simd_precise_normalize(x); }               \
    _SYSROOT_SIMD_VALUE name##count simd_normalize(name##count x) { return simd_precise_normalize(x); }                    \
    _SYSROOT_SIMD_VALUE name##count simd_precise_project(name##count x, name##count y) {                                   \
        return simd_dot(x, y) / simd_length_squared(y) * y;                                                                \
    }                                                                                                                      \
    _SYSROOT_SIMD_VALUE name##count simd_fast_project(name##count x, name##count y) { return simd_precise_project(x, y); } \
    _SYSROOT_SIMD_VALUE name##count simd_project(name##count x, name##count y) { return simd_precise_project(x, y); }
_SYSROOT_SIMD_REALS(_SYSROOT_SIMD_GEOMETRY)

/*
 * A ray x that meets a surface whose unit normal is n: thrown back, and
 * passing through where the ratio of the refractive indices is given. By
 * Snell's law the second is zero where all of the ray is reflected.
 */
#define _SYSROOT_SIMD_RAYS(name, element, count)                                                \
    _SYSROOT_SIMD_VALUE name##count simd_reflect(name##count x, name##count n) {                \
        return x - 2 * simd_dot(x, n) * n;                                                      \
    }                                                                                           \
    _SYSROOT_SIMD_VALUE name##count simd_refract(name##count x, name##count n, element ratio) { \
        const element along = simd_dot(x, n), rest = 1 - ratio * ratio * (1 - along * along);   \
        return rest >= 0 ? ratio * x - (ratio * along + __builtin_elementwise_sqrt(rest)) * n   \
                         : (name##count)0;                                                      \
    }
_SYSROOT_SIMD_RAYS(simd_float, float, 2)
_SYSROOT_SIMD_RAYS(simd_float, float, 3)
_SYSROOT_SIMD_RAYS(simd_float, float, 4)
_SYSROOT_SIMD_RAYS(simd_double, double, 2)
_SYSROOT_SIMD_RAYS(simd_double, double, 3)
_SYSROOT_SIMD_RAYS(simd_double, double, 4)

/*
 * The cross product; of two vectors in the plane, the one that stands on
 * it. And on which side something lies, by the sign of a determinant that
 * the library computes well enough for the sign to be right:
 *   orient      of vectors, whether they turn as the axes do; of points,
 *               whether the first ones do as seen from the last
 *   incircle    whether x is inside the circle through a, b and c
 *   insphere    whether x is inside the sphere through a, b, c and d
 */
#define _SYSROOT_SIMD_SPACE(name, element, suffix)                                                            \
    _SYSROOT_SIMD_VALUE name##3 simd_cross(name##2 x, name##2 y) {                                            \
        name##3 result = 0;                                                                                   \
        result.z = x.x * y.y - x.y * y.x;                                                                     \
        return result;                                                                                        \
    }                                                                                                         \
    _SYSROOT_SIMD_VALUE name##3 simd_cross(name##3 x, name##3 y) {                                            \
        return (name##3){ x.y * y.z - x.z * y.y, x.z * y.x - x.x * y.z, x.x * y.y - x.y * y.x };              \
    }                                                                                                         \
    _SYSROOT_SIMD_VALUE element simd_orient(name##2 x, name##2 y) { return _simd_orient_v##suffix##2(x, y); } \
    _SYSROOT_SIMD_VALUE element simd_orient(name##2 a, name##2 b, name##2 c) {                                \
        return _simd_orient_p##suffix##2(a, b, c);                                                            \
    }                                                                                                         \
    _SYSROOT_SIMD_VALUE element simd_incircle(name##2 x, name##2 a, name##2 b, name##2 c) {                   \
        return _simd_incircle_p##suffix##2(x, a, b, c);                                                       \
    }
_SYSROOT_SIMD_SPACE(simd_float, float, f)
_SYSROOT_SIMD_SPACE(simd_double, double, d)

_SYSROOT_SIMD_VALUE float simd_orient(simd_float3 x, simd_float3 y, simd_float3 z) { return _simd_orient_vf3(x, y, z); }
_SYSROOT_SIMD_VALUE float simd_orient(simd_float3 a, simd_float3 b, simd_float3 c, simd_float3 d) {
    return _simd_orient_pf3(a, b, c, d);
}
_SYSROOT_SIMD_VALUE float simd_insphere(simd_float3 x, simd_float3 a, simd_float3 b, simd_float3 c, simd_float3 d) {
    return _simd_insphere_pf3(x, a, b, c, d);
}
/* The library takes vectors of three doubles in memory, one after another. */
_SYSROOT_SIMD_VALUE double simd_orient(simd_double3 x, simd_double3 y, simd_double3 z) {
    const simd_double3 all[] = { x, y, z };
    return _simd_orient_vd3((const double *)all);
}
_SYSROOT_SIMD_VALUE double simd_orient(simd_double3 a, simd_double3 b, simd_double3 c, simd_double3 d) {
    const simd_double3 all[] = { a, b, c, d };
    return _simd_orient_pd3((const double *)all);
}
_SYSROOT_SIMD_VALUE double simd_insphere(simd_double3 x, simd_double3 a, simd_double3 b, simd_double3 c, simd_double3 d) {
    const simd_double3 all[] = { x, a, b, c, d };
    return _simd_insphere_pd3((const double *)all);
}

/* The names these had before. */
#define vector_cross simd_cross
#define vector_distance simd_distance
#define vector_distance_squared simd_distance_squared
#define vector_dot simd_dot
#define vector_fast_distance simd_fast_distance
#define vector_fast_length simd_fast_length
#define vector_fast_normalize simd_fast_normalize
#define vector_fast_project simd_fast_project
#define vector_length simd_length
#define vector_length_squared simd_length_squared
#define vector_norm_inf simd_norm_inf
#define vector_norm_one simd_norm_one
#define vector_normalize simd_normalize
#define vector_precise_distance simd_precise_distance
#define vector_precise_length simd_precise_length
#define vector_precise_normalize simd_precise_normalize
#define vector_precise_project simd_precise_project
#define vector_project simd_project
#define vector_reflect simd_reflect
#define vector_refract simd_refract

#endif
