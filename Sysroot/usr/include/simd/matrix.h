/*
 * Matrices. A matrix is its columns, and a vector it is multiplied by is a
 * column on its right and a row on its left.
 */
#ifndef _SYSROOT_SIMD_MATRIX_H
#define _SYSROOT_SIMD_MATRIX_H

#include <os/availability.h>
#include <simd/common.h>
#include <simd/extern.h>
#include <simd/geometry.h>
#include <simd/matrix_types.h>
#include <simd/types.h>
#include <sys/cdefs.h>

/* DO for each shape: the type's name without its shape, the type of an
 * element, the columns and the rows. */
#define _SYSROOT_SIMD_SHAPES(DO, name, element) \
    DO(name, element, 2, 2)                     \
    DO(name, element, 3, 2)                     \
    DO(name, element, 4, 2)                     \
    DO(name, element, 2, 3)                     \
    DO(name, element, 3, 3)                     \
    DO(name, element, 4, 3)                     \
    DO(name, element, 2, 4)                     \
    DO(name, element, 3, 4)                     \
    DO(name, element, 4, 4)
#define _SYSROOT_SIMD_SQUARES(DO, name, element) DO(name, element, 2) DO(name, element, 3) DO(name, element, 4)

/* The square matrices that change nothing. */
__BEGIN_DECLS
#define _SYSROOT_SIMD_IDENTITY(name, element, size) extern const simd_##name##size##x##size matrix_identity_##name##size##x##size;
_SYSROOT_SIMD_SQUARES(_SYSROOT_SIMD_IDENTITY, half, )
_SYSROOT_SIMD_SQUARES(_SYSROOT_SIMD_IDENTITY, float, )
_SYSROOT_SIMD_SQUARES(_SYSROOT_SIMD_IDENTITY, double, )
__END_DECLS

/* A matrix from its columns, from its rows, and with one diagonal and
 * zeros elsewhere. */
#define _SYSROOT_SIMD_FROM_VECTORS(name) \
    _SYSROOT_SIMD_FROM_TWO(name, 2)      \
    _SYSROOT_SIMD_FROM_THREE(name, 2)    \
    _SYSROOT_SIMD_FROM_FOUR(name, 2)     \
    _SYSROOT_SIMD_FROM_TWO(name, 3)      \
    _SYSROOT_SIMD_FROM_THREE(name, 3)    \
    _SYSROOT_SIMD_FROM_FOUR(name, 3)     \
    _SYSROOT_SIMD_FROM_TWO(name, 4)      \
    _SYSROOT_SIMD_FROM_THREE(name, 4)    \
    _SYSROOT_SIMD_FROM_FOUR(name, 4)
#define _SYSROOT_SIMD_FROM_TWO(name, count)                                                   \
    _SYSROOT_SIMD_VALUE name##2x##count simd_matrix(name##count a, name##count b) {           \
        return (name##2x##count){ { a, b } };                                                 \
    }                                                                                         \
    _SYSROOT_SIMD_VALUE name##count##x2 simd_matrix_from_rows(name##count a, name##count b) { \
        return simd_transpose(simd_matrix(a, b));                                             \
    }
#define _SYSROOT_SIMD_FROM_THREE(name, count)                                                                \
    _SYSROOT_SIMD_VALUE name##3x##count simd_matrix(name##count a, name##count b, name##count c) {           \
        return (name##3x##count){ { a, b, c } };                                                             \
    }                                                                                                        \
    _SYSROOT_SIMD_VALUE name##count##x3 simd_matrix_from_rows(name##count a, name##count b, name##count c) { \
        return simd_transpose(simd_matrix(a, b, c));                                                         \
    }
#define _SYSROOT_SIMD_FROM_FOUR(name, count)                                                                                \
    _SYSROOT_SIMD_VALUE name##4x##count simd_matrix(name##count a, name##count b, name##count c, name##count d) {           \
        return (name##4x##count){ { a, b, c, d } };                                                                         \
    }                                                                                                                       \
    _SYSROOT_SIMD_VALUE name##count##x4 simd_matrix_from_rows(name##count a, name##count b, name##count c, name##count d) { \
        return simd_transpose(simd_matrix(a, b, c, d));                                                                     \
    }
#define _SYSROOT_SIMD_DIAGONAL(name, element, size)                                     \
    _SYSROOT_SIMD_VALUE name##size##x##size simd_diagonal_matrix(name##size diagonal) { \
        name##size##x##size result = { 0 };                                             \
        for (int i = 0; i < size; i++)                                                  \
            result.columns[i][i] = diagonal[i];                                         \
        return result;                                                                  \
    }

/* Rows and columns exchanged. */
#define _SYSROOT_SIMD_TRANSPOSE(name, element, columnCount, rowCount)                                     \
    _SYSROOT_SIMD_VALUE name##rowCount##x##columnCount simd_transpose(name##columnCount##x##rowCount x) { \
        name##rowCount##x##columnCount result = { 0 };                                                    \
        for (int column = 0; column < columnCount; column++)                                              \
            for (int row = 0; row < rowCount; row++)                                                      \
                result.columns[row][column] = x.columns[column][row];                                     \
        return result;                                                                                    \
    }

/*
 * Element by element: the sum, the difference, a * x and a * x + b * y; and
 * whether every element of two matrices is the same, or no further apart
 * than a tolerance, or than a tolerance times x's element.
 */
#define _SYSROOT_SIMD_ELEMENTWISE(name, element, columnCount, rowCount) \
    _SYSROOT_SIMD_ELEMENTS(name##columnCount##x##rowCount, name##rowCount, element, columnCount)
#define _SYSROOT_SIMD_ELEMENTS(type, vector, element, columnCount)                                         \
    _SYSROOT_SIMD_VALUE type simd_add(type x, type y) {                                                    \
        for (int i = 0; i < columnCount; i++)                                                              \
            x.columns[i] += y.columns[i];                                                                  \
        return x;                                                                                          \
    }                                                                                                      \
    _SYSROOT_SIMD_VALUE type simd_sub(type x, type y) {                                                    \
        for (int i = 0; i < columnCount; i++)                                                              \
            x.columns[i] -= y.columns[i];                                                                  \
        return x;                                                                                          \
    }                                                                                                      \
    _SYSROOT_SIMD_VALUE type simd_mul(element a, type x) {                                                 \
        for (int i = 0; i < columnCount; i++)                                                              \
            x.columns[i] *= a;                                                                             \
        return x;                                                                                          \
    }                                                                                                      \
    _SYSROOT_SIMD_VALUE type matrix_scale(element a, type x) { return simd_mul(a, x); }                    \
    _SYSROOT_SIMD_VALUE type simd_linear_combination(element a, type x, element b, type y) {               \
        for (int i = 0; i < columnCount; i++)                                                              \
            x.columns[i] = a * x.columns[i] + b * y.columns[i];                                            \
        return x;                                                                                          \
    }                                                                                                      \
    _SYSROOT_SIMD_VALUE simd_bool simd_equal(type x, type y) {                                             \
        simd_bool all = 1;                                                                                 \
        for (int i = 0; i < columnCount; i++)                                                              \
            all &= simd_equal(x.columns[i], y.columns[i]);                                                 \
        return all;                                                                                        \
    }                                                                                                      \
    _SYSROOT_SIMD_VALUE simd_bool simd_almost_equal_elements(type x, type y, element tolerance) {          \
        simd_bool all = 1;                                                                                 \
        for (int i = 0; i < columnCount; i++)                                                              \
            all &= simd_all(simd_abs(x.columns[i] - y.columns[i]) <= tolerance);                           \
        return all;                                                                                        \
    }                                                                                                      \
    _SYSROOT_SIMD_VALUE simd_bool simd_almost_equal_elements_relative(type x, type y, element tolerance) { \
        simd_bool all = 1;                                                                                 \
        for (int i = 0; i < columnCount; i++)                                                              \
            all &= simd_all(simd_abs(x.columns[i] - y.columns[i]) <= tolerance * simd_abs(x.columns[i]));  \
        return all;                                                                                        \
    }

/* A matrix times a column, which is the sum of its columns by the
 * elements, and a row times a matrix, which is the transpose times it. */
#define _SYSROOT_SIMD_TIMES_VECTOR(name, element, columnCount, rowCount)                                        \
    _SYSROOT_SIMD_VALUE name##rowCount simd_mul(name##columnCount##x##rowCount x, name##columnCount y) {        \
        name##rowCount result = x.columns[0] * y[0];                                                            \
        for (int i = 1; i < columnCount; i++)                                                                   \
            result = x.columns[i] * y[i] + result;                                                              \
        return result;                                                                                          \
    }                                                                                                           \
    _SYSROOT_SIMD_VALUE name##rowCount matrix_multiply(name##columnCount##x##rowCount x, name##columnCount y) { \
        return simd_mul(x, y);                                                                                  \
    }
#define _SYSROOT_SIMD_VECTOR_TIMES(name, element, columnCount, rowCount)                                        \
    _SYSROOT_SIMD_VALUE name##columnCount simd_mul(name##rowCount x, name##columnCount##x##rowCount y) {        \
        return simd_mul(simd_transpose(y), x);                                                                  \
    }                                                                                                           \
    _SYSROOT_SIMD_VALUE name##columnCount matrix_multiply(name##rowCount x, name##columnCount##x##rowCount y) { \
        return simd_mul(x, y);                                                                                  \
    }

/* A matrix times another: each column of the second, multiplied. */
#define _SYSROOT_SIMD_TIMES_MATRIX(name, columnCount, inner, rowCount)                                                              \
    _SYSROOT_SIMD_VALUE name##columnCount##x##rowCount simd_mul(name##inner##x##rowCount x, name##columnCount##x##inner y) {        \
        name##columnCount##x##rowCount result;                                                                                      \
        for (int i = 0; i < columnCount; i++)                                                                                       \
            result.columns[i] = simd_mul(x, y.columns[i]);                                                                          \
        return result;                                                                                                              \
    }                                                                                                                               \
    _SYSROOT_SIMD_VALUE name##columnCount##x##rowCount matrix_multiply(name##inner##x##rowCount x, name##columnCount##x##inner y) { \
        return simd_mul(x, y);                                                                                                      \
    }
#define _SYSROOT_SIMD_TIMES_MATRICES(name, element, columnCount, rowCount) \
    _SYSROOT_SIMD_TIMES_MATRIX(name, columnCount, 2, rowCount)             \
    _SYSROOT_SIMD_TIMES_MATRIX(name, columnCount, 3, rowCount)             \
    _SYSROOT_SIMD_TIMES_MATRIX(name, columnCount, 4, rowCount)

/* The sum of a square matrix's diagonal, its determinant, and its inverse,
 * which the library computes. */
#define _SYSROOT_SIMD_SQUARE(name, element, suffix)                                                          \
    _SYSROOT_SIMD_VALUE element simd_trace(name##2x2 x) { return x.columns[0].x + x.columns[1].y; }          \
    _SYSROOT_SIMD_VALUE element simd_trace(name##3x3 x) {                                                    \
        return x.columns[0].x + x.columns[1].y + x.columns[2].z;                                             \
    }                                                                                                        \
    _SYSROOT_SIMD_VALUE element simd_trace(name##4x4 x) {                                                    \
        return x.columns[0].x + x.columns[1].y + x.columns[2].z + x.columns[3].w;                            \
    }                                                                                                        \
    _SYSROOT_SIMD_VALUE element simd_determinant(name##2x2 x) {                                              \
        return x.columns[0].x * x.columns[1].y - x.columns[0].y * x.columns[1].x;                            \
    }                                                                                                        \
    _SYSROOT_SIMD_VALUE element simd_determinant(name##3x3 x) {                                              \
        return simd_dot(x.columns[0], simd_cross(x.columns[1], x.columns[2]));                               \
    }                                                                                                        \
    /* By the 2 by 2 determinants of the upper and of the lower two rows. */                                 \
    _SYSROOT_SIMD_VALUE element simd_determinant(name##4x4 x) {                                              \
        const name##4 a = x.columns[0], b = x.columns[1], c = x.columns[2], d = x.columns[3];                \
        const element ab = a.x * b.y - a.y * b.x, ac = a.x * c.y - a.y * c.x, ad = a.x * d.y - a.y * d.x;    \
        const element bc = b.x * c.y - b.y * c.x, bd = b.x * d.y - b.y * d.x, cd = c.x * d.y - c.y * d.x;    \
        const element ABw = a.z * b.w - a.w * b.z, ACw = a.z * c.w - a.w * c.z, ADw = a.z * d.w - a.w * d.z; \
        const element BCw = b.z * c.w - b.w * c.z, BDw = b.z * d.w - b.w * d.z, CDw = c.z * d.w - c.w * d.z; \
        return ab * CDw - ac * BDw + ad * BCw + bc * ADw - bd * ACw + cd * ABw;                              \
    }                                                                                                        \
    _SYSROOT_SIMD_VALUE name##2x2 simd_inverse(name##2x2 x) { return __invert_##suffix##2(x); }              \
    _SYSROOT_SIMD_VALUE name##3x3 simd_inverse(name##3x3 x) { return __invert_##suffix##3(x); }              \
    _SYSROOT_SIMD_VALUE name##4x4 simd_inverse(name##4x4 x) { return __invert_##suffix##4(x); }

#define _SYSROOT_SIMD_MATRICES(name, element, suffix)                 \
    _SYSROOT_SIMD_SHAPES(_SYSROOT_SIMD_TRANSPOSE, name, element)      \
    _SYSROOT_SIMD_FROM_VECTORS(name)                                  \
    _SYSROOT_SIMD_SQUARES(_SYSROOT_SIMD_DIAGONAL, name, element)      \
    _SYSROOT_SIMD_SHAPES(_SYSROOT_SIMD_ELEMENTWISE, name, element)    \
    _SYSROOT_SIMD_SHAPES(_SYSROOT_SIMD_TIMES_VECTOR, name, element)   \
    _SYSROOT_SIMD_SHAPES(_SYSROOT_SIMD_VECTOR_TIMES, name, element)   \
    _SYSROOT_SIMD_SHAPES(_SYSROOT_SIMD_TIMES_MATRICES, name, element) \
    _SYSROOT_SIMD_SQUARE(name, element, suffix)
_SYSROOT_SIMD_MATRICES(simd_float, float, f)
_SYSROOT_SIMD_MATRICES(simd_double, double, d)

/* The names these had before. */
#define matrix_add simd_add
#define matrix_almost_equal_elements simd_almost_equal_elements
#define matrix_almost_equal_elements_relative simd_almost_equal_elements_relative
#define matrix_determinant simd_determinant
#define matrix_equal simd_equal
#define matrix_from_columns simd_matrix
#define matrix_from_diagonal simd_diagonal_matrix
#define matrix_from_rows simd_matrix_from_rows
#define matrix_invert simd_inverse
#define matrix_linear_combination simd_linear_combination
#define matrix_sub simd_sub
#define matrix_trace simd_trace
#define matrix_transpose simd_transpose

#endif
