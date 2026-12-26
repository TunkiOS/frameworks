/* What the headers' inline functions call in the system's library. */
#ifndef _SYSROOT_SIMD_EXTERN_H
#define _SYSROOT_SIMD_EXTERN_H

#include <simd/types.h>
#include <sys/cdefs.h>

__BEGIN_DECLS

/* The signs that simd_orient, simd_incircle and simd_insphere give: of
 * vectors (v) and of points (p). */
float _simd_orient_vf2(simd_float2 x, simd_float2 y);
float _simd_orient_pf2(simd_float2 a, simd_float2 b, simd_float2 c);
float _simd_incircle_pf2(simd_float2 x, simd_float2 a, simd_float2 b, simd_float2 c);
float _simd_orient_vf3(simd_float3 x, simd_float3 y, simd_float3 z);
float _simd_orient_pf3(simd_float3 a, simd_float3 b, simd_float3 c, simd_float3 d);
float _simd_insphere_pf3(simd_float3 x, simd_float3 a, simd_float3 b, simd_float3 c, simd_float3 d);
double _simd_orient_vd2(simd_double2 x, simd_double2 y);
double _simd_orient_pd2(simd_double2 a, simd_double2 b, simd_double2 c);
double _simd_incircle_pd2(simd_double2 x, simd_double2 a, simd_double2 b, simd_double2 c);
double _simd_orient_vd3(const double *vectors);
double _simd_orient_pd3(const double *points);
double _simd_insphere_pd3(const double *points);

/* The inverse of a square matrix. */
simd_float2x2 __invert_f2(simd_float2x2 matrix);
simd_float3x3 __invert_f3(simd_float3x3 matrix);
simd_float4x4 __invert_f4(simd_float4x4 matrix);
simd_double2x2 __invert_d2(simd_double2x2 matrix);
simd_double3x3 __invert_d3(simd_double3x3 matrix);
simd_double4x4 __invert_d4(simd_double4x4 matrix);

__END_DECLS

#endif
