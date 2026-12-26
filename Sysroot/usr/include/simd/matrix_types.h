/* The matrix types by the names they had before: matrix_float4x4. */
#ifndef _SYSROOT_SIMD_MATRIX_TYPES_H
#define _SYSROOT_SIMD_MATRIX_TYPES_H

#include <simd/types.h>

#define _SYSROOT_SIMD_OLDER_MATRICES(name)       \
    typedef simd_##name##2x2 matrix_##name##2x2; \
    typedef simd_##name##3x2 matrix_##name##3x2; \
    typedef simd_##name##4x2 matrix_##name##4x2; \
    typedef simd_##name##2x3 matrix_##name##2x3; \
    typedef simd_##name##3x3 matrix_##name##3x3; \
    typedef simd_##name##4x3 matrix_##name##4x3; \
    typedef simd_##name##2x4 matrix_##name##2x4; \
    typedef simd_##name##3x4 matrix_##name##3x4; \
    typedef simd_##name##4x4 matrix_##name##4x4;

_SYSROOT_SIMD_OLDER_MATRICES(half)
_SYSROOT_SIMD_OLDER_MATRICES(float)
_SYSROOT_SIMD_OLDER_MATRICES(double)

#endif
