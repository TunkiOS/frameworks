/*
 * simd's matrices and quaternions, and every other type.
 *
 * A matrix is its columns: simd_float4x3 has four columns of three rows.
 */
#ifndef _SYSROOT_SIMD_TYPES_H
#define _SYSROOT_SIMD_TYPES_H

#include <simd/packed.h>
#include <simd/vector_types.h>

/* The nine shapes of matrices of one element. */
#define _SYSROOT_SIMD_MATRIX_TYPE(name, columnCount, rowCount) \
    typedef struct {                                           \
        name##rowCount columns[columnCount];                   \
    } name##columnCount##x##rowCount;
#define _SYSROOT_SIMD_MATRIX_TYPES(name)  \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 2, 2) \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 3, 2) \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 4, 2) \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 2, 3) \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 3, 3) \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 4, 3) \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 2, 4) \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 3, 4) \
    _SYSROOT_SIMD_MATRIX_TYPE(name, 4, 4)

_SYSROOT_SIMD_MATRIX_TYPES(simd_half)
_SYSROOT_SIMD_MATRIX_TYPES(simd_float)
_SYSROOT_SIMD_MATRIX_TYPES(simd_double)

/* Quaternions: x, y and z are the imaginary part, w the real one. */
typedef struct {
    simd_half4 vector;
} simd_quath;
typedef struct {
    simd_float4 vector;
} simd_quatf;
typedef struct {
    simd_double4 vector;
} simd_quatd;

#endif
