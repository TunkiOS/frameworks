/* What the functions of <simd/simd.h> give, where the headers' own code
   works it out. simd.txt is what the macOS SDK's headers give, on macOS 27.0,
   to as many digits as rounding leaves alike. */
#include <simd/simd.h>
#include <stdio.h>
#include <tgmath.h>

static void show(const char *name, int count, const float *x) {
    printf("%s:", name);
    /* Adding 0 makes a zero that rounding left negative positive. */
    for (int i = 0; i < count; i++) printf(" %.4f", roundf(x[i] * 1e4f) / 1e4f + 0.0f);
    printf("\n");
}
#define SHOW(name, count, value) do { __typeof__(value) shown = value; show(name, count, (const float *)&shown); } while (0)
#define QUATERNION(name, value) SHOW(name, 4, (value).vector)

static void turn(const char *name, float angle, simd_float3 axis) {
    simd_quatf q = simd_quaternion(angle, simd_normalize(axis));
    simd_float3x3 matrix = simd_matrix3x3(q);
    printf("%s\n", name);
    QUATERNION("  quaternion", q);
    for (int i = 0; i < 3; i++) SHOW("  column", 3, matrix.columns[i]);
    QUATERNION("  from the matrix", simd_quaternion(matrix));
    QUATERNION("  from 4x4", simd_quaternion(simd_matrix4x4(q)));
    simd_quatd d = simd_quaternion(simd_matrix3x3(simd_quaternion((double)angle, simd_normalize(simd_double(axis)))));
    QUATERNION("  double", ((simd_quatf){ simd_float(d.vector) }));
}

int main(void) {
    simd_float3 x = { 1, 2, 3 }, y = { -4, 5, 7 };
    SHOW("cross", 3, simd_cross(x, y));
    SHOW("cross of axes", 3, simd_cross((simd_float3){ 1, 0, 0 }, (simd_float3){ 0, 1, 0 }));
    SHOW("cross in the plane", 3, simd_cross(x.xy, y.xy));
    simd_double3 wide = simd_cross(simd_double(x), simd_double(y));
    SHOW("cross of doubles", 3, simd_float(wide));
    simd_float3 down = simd_normalize((simd_float3){ 1, -1, 0 }), up = { 0, 1, 0 };
    SHOW("reflect", 3, simd_reflect(down, up));
    SHOW("refract", 3, simd_refract(down, up, 0.7f));
    SHOW("refract at a grazing angle", 3, simd_refract(down, up, 1.5f));

    /* One turn for each part a quaternion can be read from: the real one,
       and each of the others when the trace is negative. */
    turn("small turn", 0.5f, x);
    turn("about x", 3, (simd_float3){ 5, 1, 2 });
    turn("about y", 3, (simd_float3){ 1, -5, 2 });
    turn("about z", 3, (simd_float3){ 1, 2, -5 });
    turn("trace just positive", 2, (simd_float3){ -5, 1, 2 });
    turn("half a turn", 3.14159265f, up);

    simd_quatf q = simd_quaternion(0.5f, up), p = simd_quaternion(1.0f, simd_normalize(x));
    QUATERNION("product", simd_mul(p, q));
    SHOW("act", 3, simd_act(p, y));
    QUATERNION("slerp", simd_slerp(p, q, 0.25f));
    QUATERNION("slerp the longer way", simd_slerp_longest(p, q, 0.25f));
    QUATERNION("onto", simd_quaternion(simd_normalize(x), simd_normalize(y)));

    /* QUIRK: the spline is not Shoemake's between its ends. */
    simd_quatf r = simd_quaternion(2.0f, simd_normalize(y)), s = simd_quaternion(1.5f, (simd_float3){ 0, 0, 1 });
    QUATERNION("spline at 0", simd_spline(p, q, r, s, 0));
    QUATERNION("spline at 0.3", simd_spline(p, q, r, s, 0.3f));
    QUATERNION("spline at 1", simd_spline(p, q, r, s, 1));

    /* QUIRK: fdim of an infinity and itself is a NaN. */
    simd_float4 more = { INFINITY, 1, 3, NAN }, less = { INFINITY, 2, 1, 1 }, fdims = fdim(more, less);
    printf("fdim: nan %d, %g %g, nan %d\n", isnan(fdims.x) != 0, fdims.y, fdims.z, isnan(fdims.w) != 0);

    SHOW("min", 2, simd_min((simd_float2){ 1, NAN }, (simd_float2){ NAN, 2 }));
    SHOW("clamp, mix", 4, ((simd_float4){ simd_clamp(5.f, 0.f, 1.f), simd_clamp(-5.f, 0.f, 1.f), simd_mix(2.f, 4.f, .25f), 0 }));
    printf("fract of -1e-20 is below 1: %d\n", simd_fract(-1e-20f) < 1);
    simd_int4 mask = { 0, 1, 0x7fffffff, (int)0x80000000 };
    printf("any %d, all %d\n", simd_any(mask) != 0, simd_all(mask) != 0);
    simd_float3x3 matrix = simd_matrix((simd_float3){ 2, 0, 1 }, (simd_float3){ 1, 3, 0 }, (simd_float3){ 0, 1, 4 });
    SHOW("determinant", 1, simd_determinant(matrix));
    SHOW("matrix times vector", 3, simd_mul(matrix, x));
    SHOW("vector times matrix", 3, simd_mul(x, matrix));
    SHOW("inverse's first column", 3, simd_inverse(matrix).columns[0]);
    return 0;
}
