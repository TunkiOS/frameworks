/*
 * Quaternions, as rotations of space. One of length 1 turns by an angle
 * about an axis: its real part is the cosine of half the angle, and its
 * imaginary part the axis times the sine. It and its negative are the same
 * rotation.
 */
#ifndef _SYSROOT_SIMD_QUATERNION_H
#define _SYSROOT_SIMD_QUATERNION_H

#include <simd/common.h>
#include <simd/geometry.h>
#include <simd/math.h>
#include <simd/matrix.h>
#include <simd/types.h>

#define _SYSROOT_SIMD_QUATERNION_PARTS(type, name, element)                                       \
    /* From the four parts, from them in memory, and from a vector of them. */                    \
    _SYSROOT_SIMD_VALUE type simd_quaternion(element ix, element iy, element iz, element r) {     \
        return (type){ { ix, iy, iz, r } };                                                       \
    }                                                                                             \
    _SYSROOT_SIMD_PLACE type simd_quaternion(const element *parts) {                              \
        return (type){ { parts[0], parts[1], parts[2], parts[3] } };                              \
    }                                                                                             \
    _SYSROOT_SIMD_VALUE type simd_quaternion(name##4 parts) { return (type){ parts }; }           \
    _SYSROOT_SIMD_VALUE element simd_real(type q) { return q.vector.w; }                          \
    _SYSROOT_SIMD_VALUE name##3 simd_imag(type q) { return q.vector.xyz; }                        \
                                                                                                  \
    /* As vectors of four: sums, products with a number, length. */                               \
    _SYSROOT_SIMD_VALUE type simd_add(type p, type q) { return (type){ p.vector + q.vector }; }   \
    _SYSROOT_SIMD_VALUE type simd_sub(type p, type q) { return (type){ p.vector - q.vector }; }   \
    _SYSROOT_SIMD_VALUE type simd_negate(type q) { return (type){ -q.vector }; }                  \
    _SYSROOT_SIMD_VALUE type simd_mul(type q, element a) { return (type){ q.vector * a }; }       \
    _SYSROOT_SIMD_VALUE type simd_mul(element a, type q) { return (type){ a * q.vector }; }       \
    _SYSROOT_SIMD_VALUE element simd_dot(type p, type q) { return simd_dot(p.vector, q.vector); } \
    _SYSROOT_SIMD_VALUE element simd_length(type q) { return simd_length(q.vector); }

/* What needs the C library's functions has their suffix: f for float. */
#define _SYSROOT_SIMD_QUATERNION(type, name, element, f)                                                                  \
    _SYSROOT_SIMD_QUATERNION_PARTS(type, name, element)                                                                   \
                                                                                                                          \
    /* At length 1; the zero quaternion is taken as no rotation. */                                                       \
    _SYSROOT_SIMD_VALUE type simd_normalize(type q) {                                                                     \
        const element squared = simd_length_squared(q.vector);                                                            \
        if (squared == 0) return simd_quaternion(0, 0, 0, (element)1);                                                    \
        return (type){ q.vector * simd_rsqrt(squared) };                                                                  \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE type simd_conjugate(type q) {                                                                     \
        return (type){ { -q.vector.x, -q.vector.y, -q.vector.z, q.vector.w } };                                           \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE type simd_inverse(type q) {                                                                       \
        return simd_mul(simd_conjugate(q), simd_recip(simd_length_squared(q.vector)));                                    \
    }                                                                                                                     \
                                                                                                                          \
    /* Hamilton's product: the rotation q and then p. */                                                                  \
    _SYSROOT_SIMD_VALUE type simd_mul(type p, type q) {                                                                   \
        const name##4 a = p.vector, b = q.vector;                                                                         \
        const name##4 signsX = { 1, -1, 1, -1 }, signsY = { 1, 1, -1, -1 }, signsZ = { -1, 1, 1, -1 };                    \
        return (type){ a.w * b + a.x * signsX * b.wzyx + a.y * signsY * b.zwxy + a.z * signsZ * b.yxwz };                 \
    }                                                                                                                     \
                                                                                                                          \
    /* A vector turned by a rotation: the imaginary part of q v q*, which is                                              \
     * longer than v by the square of q's length. */                                                                      \
    _SYSROOT_SIMD_VALUE name##3 simd_act(type q, name##3 v) {                                                             \
        const name##3 i = simd_imag(q);                                                                                   \
        const element r = q.vector.w;                                                                                     \
        return (r * r - simd_dot(i, i)) * v + 2 * simd_dot(i, v) * i + 2 * r * simd_cross(i, v);                          \
    }                                                                                                                     \
                                                                                                                          \
    /* By an angle about an axis of length 1, and what those are of a                                                     \
     * rotation. */                                                                                                       \
    _SYSROOT_SIMD_VALUE type simd_quaternion(element angle, name##3 axis) {                                               \
        const element half = angle / 2;                                                                                   \
        const name##3 imaginary = __builtin_sin##f(half) * axis;                                                          \
        return simd_quaternion(imaginary.x, imaginary.y, imaginary.z, __builtin_cos##f(half));                            \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE element simd_angle(type q) {                                                                      \
        return 2 * __builtin_atan2##f(simd_length(simd_imag(q)), q.vector.w);                                             \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE name##3 simd_axis(type q) { return simd_normalize(simd_imag(q)); }                                \
                                                                                                                          \
    /* The shortest turn of one unit vector onto another: twice the turn                                                  \
     * onto the direction halfway. The cosine of half an obtuse angle is                                                  \
     * taken from how long the sum of the two is, which loses nothing as                                                  \
     * they get to be opposite. Between opposite ones every way round is as                                               \
     * short, and it is about an axis across the smallest part of from. */                                                \
    _SYSROOT_SIMD_VALUE type simd_quaternion(name##3 from, name##3 to) {                                                  \
        const name##3 sum = from + to;                                                                                    \
        if (simd_length_squared(sum) == 0) {                                                                              \
            const name##3 size = simd_abs(from);                                                                          \
            const name##3 across = size.x <= size.y && size.x <= size.z ? (name##3){ 1, 0, 0 }                            \
                                   : size.y <= size.z                   ? (name##3){ 0, 1, 0 }                            \
                                                                        : (name##3){ 0, 0, 1 };                           \
            const name##3 axis = simd_normalize(simd_cross(from, across));                                                \
            return simd_quaternion(axis.x, axis.y, axis.z, 0);                                                            \
        }                                                                                                                 \
        const name##3 halfway = simd_normalize(sum), imaginary = simd_cross(from, halfway);                               \
        return simd_quaternion(imaginary.x, imaginary.y, imaginary.z,                                                     \
                               simd_dot(from, to) >= 0 ? simd_dot(from, halfway) : simd_length(sum) / 2);                 \
    }                                                                                                                     \
                                                                                                                          \
    /* The rotation a matrix is, and the matrix of a rotation. Sums and                                                   \
     * differences of a rotation matrix's elements give four times the product                                            \
     * of each two of the quaternion's parts. All of those with one part are                                              \
     * the quaternion times four times that part, whose own square is among                                               \
     * them. The part is the real one if the trace is not negative, and else                                              \
     * the largest; it comes out positive, which picks between the quaternion                                             \
     * and its negative. */                                                                                               \
    _SYSROOT_SIMD_VALUE type simd_quaternion(name##3x3 matrix) {                                                          \
        const name##3 a = matrix.columns[0], b = matrix.columns[1], c = matrix.columns[2];                                \
        const element xy = a.y + b.x, xz = a.z + c.x, yz = b.z + c.y;                                                     \
        const element xr = b.z - c.y, yr = c.x - a.z, zr = a.y - b.x;                                                     \
        const name##4 products[4] = { { 1 + a.x - b.y - c.z, xy, xz, xr },                                                \
                                      { xy, 1 - a.x + b.y - c.z, yz, yr },                                                \
                                      { xz, yz, 1 - a.x - b.y + c.z, zr },                                                \
                                      { xr, yr, zr, 1 + a.x + b.y + c.z } };                                              \
        int part = 3;                                                                                                     \
        if (a.x + b.y + c.z < 0) {                                                                                        \
            part = 0;                                                                                                     \
            for (int i = 1; i < 3; i++)                                                                                   \
                if (products[i][i] > products[part][part]) part = i;                                                      \
        }                                                                                                                 \
        return simd_quaternion(products[part] / (2 * __builtin_sqrt##f(products[part][part])));                           \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE type simd_quaternion(name##4x4 matrix) {                                                          \
        return simd_quaternion(simd_matrix(matrix.columns[0].xyz, matrix.columns[1].xyz, matrix.columns[2].xyz));         \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE name##3x3 simd_matrix3x3(type q) {                                                                \
        const element x = q.vector.x, y = q.vector.y, z = q.vector.z, r = q.vector.w;                                     \
        return simd_matrix((name##3){ r * r + x * x - y * y - z * z, 2 * (x * y + z * r), 2 * (x * z - y * r) },          \
                           (name##3){ 2 * (x * y - z * r), r * r - x * x + y * y - z * z, 2 * (y * z + x * r) },          \
                           (name##3){ 2 * (x * z + y * r), 2 * (y * z - x * r), r * r - x * x - y * y + z * z });         \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE name##4x4 simd_matrix4x4(type q) {                                                                \
        const name##3x3 turn = simd_matrix3x3(q);                                                                         \
        return simd_matrix((name##4){ turn.columns[0].x, turn.columns[0].y, turn.columns[0].z, 0 },                       \
                           (name##4){ turn.columns[1].x, turn.columns[1].y, turn.columns[1].z, 0 },                       \
                           (name##4){ turn.columns[2].x, turn.columns[2].y, turn.columns[2].z, 0 },                       \
                           (name##4){ 0, 0, 0, 1 });                                                                      \
    }                                                                                                                     \
                                                                                                                          \
    /* The exponential of s + v is exp(s) (cos |v| + sin |v| v / |v|), and                                                \
     * the logarithm undoes it. */                                                                                        \
    _SYSROOT_SIMD_VALUE type __tg_exp(type q) {                                                                           \
        const element length = simd_length(simd_imag(q)), size = __builtin_exp##f(q.vector.w);                            \
        const element each = length == 0 ? 1 : __builtin_sin##f(length) / length;                                         \
        const name##3 imaginary = size * each * simd_imag(q);                                                             \
        return simd_quaternion(imaginary.x, imaginary.y, imaginary.z, size * __builtin_cos##f(length));                   \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE type __tg_log(type q) {                                                                           \
        const element length = simd_length(simd_imag(q));                                                                 \
        const element each = length == 0 ? 0 : __builtin_atan2##f(length, q.vector.w) / length;                           \
        const name##3 imaginary = each * simd_imag(q);                                                                    \
        return simd_quaternion(imaginary.x, imaginary.y, imaginary.z, __builtin_log##f(simd_length(q)));                  \
    }                                                                                                                     \
                                                                                                                          \
    /* From p at 0 to q at 1 at an even speed along the great circle of the                                               \
     * unit quaternions, which are angle apart. */                                                                        \
    _SYSROOT_SIMD_VALUE type _sysroot_simd_arc(type p, type q, element t) {                                               \
        const element angle = 2 * __builtin_atan2##f(simd_length(p.vector - q.vector), simd_length(p.vector + q.vector)); \
        const element whole = __builtin_sin##f(angle), rest = 1 - t;                                                      \
        if (whole == 0) return simd_normalize((type){ rest * p.vector + t * q.vector });                                  \
        return simd_normalize((type){ __builtin_sin##f(rest * angle) / whole * p.vector +                                 \
                                      __builtin_sin##f(t * angle) / whole * q.vector });                                  \
    }                                                                                                                     \
    /* The shorter way, and the longer: of q and its negative, one is nearer                                              \
     * to p. */                                                                                                           \
    _SYSROOT_SIMD_VALUE type simd_slerp(type p, type q, element t) {                                                      \
        return _sysroot_simd_arc(p, simd_dot(p, q) >= 0 ? q : simd_negate(q), t);                                         \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE type simd_slerp_longest(type p, type q, element t) {                                              \
        return _sysroot_simd_arc(p, simd_dot(p, q) >= 0 ? simd_negate(q) : q, t);                                         \
    }                                                                                                                     \
                                                                                                                          \
    /* Shoemake's curves. The spline goes from b at 0 to c at 1, by a and d                                               \
     * before and after them, so that one after another joins without a                                                   \
     * corner; the Bezier curve goes from a to d, and is pulled toward b and c.                                           \
     *                                                                                                                    \
     * QUIRK: the spline's inner points are at * exp(-(log(before / at) +                                                 \
     * log(after / at)) / 4), with the exponential on the right though the                                                \
     * quotients have at on the right, too. Observed on macOS 27.0 by calling                                             \
     * simd_spline and comparing it with this and with Shoemake's form, which                                             \
     * gives other points between b and c. */                                                                             \
    _SYSROOT_SIMD_VALUE type _sysroot_simd_inner(type before, type at, type after) {                                      \
        const type back = simd_inverse(at);                                                                               \
        const type bend = simd_add(__tg_log(simd_mul(after, back)), __tg_log(simd_mul(before, back)));                    \
        return simd_normalize(simd_mul(at, __tg_exp(simd_mul((element)-0.25, bend))));                                    \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE type simd_spline(type a, type b, type c, type d, element t) {                                     \
        const type outer = _sysroot_simd_arc(b, c, t);                                                                    \
        const type inner = _sysroot_simd_arc(_sysroot_simd_inner(a, b, c), _sysroot_simd_inner(b, c, d), t);              \
        return _sysroot_simd_arc(outer, inner, 2 * t * (1 - t));                                                          \
    }                                                                                                                     \
    _SYSROOT_SIMD_VALUE type simd_bezier(type a, type b, type c, type d, element t) {                                     \
        const type ab = _sysroot_simd_arc(a, b, t), bc = _sysroot_simd_arc(b, c, t), cd = _sysroot_simd_arc(c, d, t);     \
        return _sysroot_simd_arc(_sysroot_simd_arc(ab, bc, t), _sysroot_simd_arc(bc, cd, t), t);                          \
    }

_SYSROOT_SIMD_QUATERNION(simd_quatf, simd_float, float, f)
_SYSROOT_SIMD_QUATERNION(simd_quatd, simd_double, double, )

#ifndef __cplusplus
/* For <tgmath.h>'s exp and log. */
static simd_quatf __attribute__((__overloadable__)) __tg_promote(simd_quatf);
static simd_quatd __attribute__((__overloadable__)) __tg_promote(simd_quatd);
#endif

#endif
