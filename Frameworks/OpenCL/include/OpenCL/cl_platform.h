#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <AvailabilityMacros.h>
#include <stdint.h>
#include <stddef.h>
#ifdef __x86_64__
#include <xmmintrin.h>
#include <emmintrin.h>
#include <mmintrin.h>
#endif

typedef int8_t cl_char;
typedef uint8_t cl_uchar;
typedef int16_t cl_short __attribute__((aligned(2)));
typedef uint16_t cl_ushort __attribute__((aligned(2)));
typedef int32_t cl_int __attribute__((aligned(4)));
typedef uint32_t cl_uint __attribute__((aligned(4)));
typedef int64_t cl_long __attribute__((aligned(8)));
typedef uint64_t cl_ulong __attribute__((aligned(8)));
typedef uint16_t cl_half __attribute__((aligned(2)));
typedef float cl_float __attribute__((aligned(4)));
typedef double cl_double __attribute__((aligned(8)));

#define CL_CHAR_BIT 8
#define CL_SCHAR_MAX 127
#define CL_SCHAR_MIN (-127-1)
#define CL_CHAR_MAX CL_SCHAR_MAX
#define CL_CHAR_MIN CL_SCHAR_MIN
#define CL_UCHAR_MAX 255
#define CL_SHRT_MAX 32767
#define CL_SHRT_MIN (-32767-1)
#define CL_USHRT_MAX 65535
#define CL_INT_MAX 2147483647
#define CL_INT_MIN (-2147483647-1)
#define CL_UINT_MAX 0xffffffffU
#define CL_LONG_MAX ((cl_long) 0x7FFFFFFFFFFFFFFFLL)
#define CL_LONG_MIN ((cl_long) -0x7FFFFFFFFFFFFFFFLL - 1LL)
#define CL_ULONG_MAX ((cl_ulong) 0xFFFFFFFFFFFFFFFFULL)
#define CL_FLT_DIG 6
#define CL_FLT_MANT_DIG 24
#define CL_FLT_MAX_10_EXP +38
#define CL_FLT_MAX_EXP +128
#define CL_FLT_MIN_10_EXP -37
#define CL_FLT_MIN_EXP -125
#define CL_FLT_RADIX 2
#define CL_FLT_MAX 0x1.fffffep127f
#define CL_FLT_MIN 0x1.0p-126f
#define CL_FLT_EPSILON 0x1.0p-23f
#define CL_DBL_DIG 15
#define CL_DBL_MANT_DIG 53
#define CL_DBL_MAX_10_EXP +308
#define CL_DBL_MAX_EXP +1024
#define CL_DBL_MIN_10_EXP -307
#define CL_DBL_MIN_EXP -1021
#define CL_DBL_RADIX 2
#define CL_DBL_MAX 0x1.fffffffffffffp1023
#define CL_DBL_MIN 0x1.0p-1022
#define CL_DBL_EPSILON 0x1.0p-52
#define CL_M_E 2.718281828459045090796
#define CL_M_LOG2E 1.442695040888963387005
#define CL_M_LOG10E 0.434294481903251816668
#define CL_M_LN2 0.693147180559945286227
#define CL_M_LN10 2.302585092994045901094
#define CL_M_PI 3.141592653589793115998
#define CL_M_PI_2 1.570796326794896557999
#define CL_M_PI_4 0.785398163397448278999
#define CL_M_1_PI 0.318309886183790691216
#define CL_M_2_PI 0.636619772367581382433
#define CL_M_2_SQRTPI 1.128379167095512558561
#define CL_M_SQRT2 1.414213562373095145475
#define CL_M_SQRT1_2 0.707106781186547572737
#define CL_M_E_F 2.71828174591064f
#define CL_M_LOG2E_F 1.44269502162933f
#define CL_M_LOG10E_F 0.43429449200630f
#define CL_M_LN2_F 0.69314718246460f
#define CL_M_LN10_F 2.30258512496948f
#define CL_M_PI_F 3.14159274101257f
#define CL_M_PI_2_F 1.57079637050629f
#define CL_M_PI_4_F 0.78539818525314f
#define CL_M_1_PI_F 0.31830987334251f
#define CL_M_2_PI_F 0.63661974668503f
#define CL_M_2_SQRTPI_F 1.12837922573090f
#define CL_M_SQRT2_F 1.41421353816986f
#define CL_M_SQRT1_2_F 0.70710676908493f
#define CL_MAXFLOAT CL_FLT_MAX

typedef unsigned int cl_GLuint;
typedef int cl_GLint;
typedef unsigned int cl_GLenum;
#ifdef __x86_64__
typedef float __cl_float4 __attribute__((ext_vector_type(4)));

#define __CL_FLOAT4__ 1

typedef cl_uchar __cl_uchar16 __attribute__((ext_vector_type(16)));
typedef cl_char __cl_char16 __attribute__((ext_vector_type(16)));
typedef cl_ushort __cl_ushort8 __attribute__((ext_vector_type(8)));
typedef cl_short __cl_short8 __attribute__((ext_vector_type(8)));
typedef cl_uint __cl_uint4 __attribute__((ext_vector_type(4)));
typedef cl_int __cl_int4 __attribute__((ext_vector_type(4)));
typedef cl_ulong __cl_ulong2 __attribute__((ext_vector_type(2)));
typedef cl_long __cl_long2 __attribute__((ext_vector_type(2)));
typedef cl_double __cl_double2 __attribute__((ext_vector_type(2)));

#define __CL_UCHAR16__ 1
#define __CL_CHAR16__ 1
#define __CL_USHORT8__ 1
#define __CL_SHORT8__ 1
#define __CL_INT4__ 1
#define __CL_UINT4__ 1
#define __CL_ULONG2__ 1
#define __CL_LONG2__ 1
#define __CL_DOUBLE2__ 1

typedef cl_uchar __cl_uchar8 __attribute__((ext_vector_type(8)));
typedef cl_char __cl_char8 __attribute__((ext_vector_type(8)));
typedef cl_ushort __cl_ushort4 __attribute__((ext_vector_type(4)));
typedef cl_short __cl_short4 __attribute__((ext_vector_type(4)));
typedef cl_uint __cl_uint2 __attribute__((ext_vector_type(2)));
typedef cl_int __cl_int2 __attribute__((ext_vector_type(2)));
typedef cl_ulong __cl_ulong1 __attribute__((ext_vector_type(1)));
typedef cl_long __cl_long1 __attribute__((ext_vector_type(1)));

#define __CL_UCHAR8__ 1
#define __CL_CHAR8__ 1
#define __CL_USHORT4__ 1
#define __CL_SHORT4__ 1
#define __CL_INT2__ 1
#define __CL_UINT2__ 1
#define __CL_ULONG1__ 1
#define __CL_LONG1__ 1
#endif
#define CL_HAS_NAMED_VECTOR_FIELDS 1
#define CL_HAS_HI_LO_VECTOR_FIELDS 1

typedef union {
    cl_char s[2] __attribute__((aligned(2)));
    struct {
        cl_char x;
        cl_char y;
    };
    struct {
        cl_char s0;
        cl_char s1;
    };
    struct {
        cl_char lo;
        cl_char hi;
    };
} cl_char2;

typedef union {
    cl_char s[4] __attribute__((aligned(4)));
    struct {
        cl_char x;
        cl_char y;
        cl_char z;
        cl_char w;
    };
    struct {
        cl_char s0;
        cl_char s1;
        cl_char s2;
        cl_char s3;
    };
    struct {
        cl_char2 lo;
        cl_char2 hi;
    };
} cl_char4;
typedef cl_char4 cl_char3;
#ifndef __x86_64__

typedef union {
    cl_char s[8] __attribute__((aligned(8)));
    struct {
        cl_char x;
        cl_char y;
        cl_char z;
        cl_char w;
    };
    struct {
        cl_char s0;
        cl_char s1;
        cl_char s2;
        cl_char s3;
        cl_char s4;
        cl_char s5;
        cl_char s6;
        cl_char s7;
    };
    struct {
        cl_char4 lo;
        cl_char4 hi;
    };
} cl_char8;
#else

typedef union {
    cl_char s[8] __attribute__((aligned(8)));
    struct {
        cl_char x;
        cl_char y;
        cl_char z;
        cl_char w;
    };
    struct {
        cl_char s0;
        cl_char s1;
        cl_char s2;
        cl_char s3;
        cl_char s4;
        cl_char s5;
        cl_char s6;
        cl_char s7;
    };
    struct {
        cl_char4 lo;
        cl_char4 hi;
    };
    __cl_char8 v8;
} cl_char8;
#endif
#ifndef __x86_64__

typedef union {
    cl_char s[16] __attribute__((aligned(16)));
    struct {
        cl_char x;
        cl_char y;
        cl_char z;
        cl_char w;
        cl_char __spacer4;
        cl_char __spacer5;
        cl_char __spacer6;
        cl_char __spacer7;
        cl_char __spacer8;
        cl_char __spacer9;
        cl_char sa;
        cl_char sb;
        cl_char sc;
        cl_char sd;
        cl_char se;
        cl_char sf;
    };
    struct {
        cl_char s0;
        cl_char s1;
        cl_char s2;
        cl_char s3;
        cl_char s4;
        cl_char s5;
        cl_char s6;
        cl_char s7;
        cl_char s8;
        cl_char s9;
        cl_char sA;
        cl_char sB;
        cl_char sC;
        cl_char sD;
        cl_char sE;
        cl_char sF;
    };
    struct {
        cl_char8 lo;
        cl_char8 hi;
    };
} cl_char16;
#else

typedef union {
    cl_char s[16] __attribute__((aligned(16)));
    struct {
        cl_char x;
        cl_char y;
        cl_char z;
        cl_char w;
        cl_char __spacer4;
        cl_char __spacer5;
        cl_char __spacer6;
        cl_char __spacer7;
        cl_char __spacer8;
        cl_char __spacer9;
        cl_char sa;
        cl_char sb;
        cl_char sc;
        cl_char sd;
        cl_char se;
        cl_char sf;
    };
    struct {
        cl_char s0;
        cl_char s1;
        cl_char s2;
        cl_char s3;
        cl_char s4;
        cl_char s5;
        cl_char s6;
        cl_char s7;
        cl_char s8;
        cl_char s9;
        cl_char sA;
        cl_char sB;
        cl_char sC;
        cl_char sD;
        cl_char sE;
        cl_char sF;
    };
    struct {
        cl_char8 lo;
        cl_char8 hi;
    };
    __cl_char8 v8[2];
    __cl_char16 v16;
} cl_char16;
#endif

typedef union {
    cl_uchar s[2] __attribute__((aligned(2)));
    struct {
        cl_uchar x;
        cl_uchar y;
    };
    struct {
        cl_uchar s0;
        cl_uchar s1;
    };
    struct {
        cl_uchar lo;
        cl_uchar hi;
    };
} cl_uchar2;

typedef union {
    cl_uchar s[4] __attribute__((aligned(4)));
    struct {
        cl_uchar x;
        cl_uchar y;
        cl_uchar z;
        cl_uchar w;
    };
    struct {
        cl_uchar s0;
        cl_uchar s1;
        cl_uchar s2;
        cl_uchar s3;
    };
    struct {
        cl_uchar2 lo;
        cl_uchar2 hi;
    };
} cl_uchar4;
typedef cl_uchar4 cl_uchar3;
#ifndef __x86_64__

typedef union {
    cl_uchar s[8] __attribute__((aligned(8)));
    struct {
        cl_uchar x;
        cl_uchar y;
        cl_uchar z;
        cl_uchar w;
    };
    struct {
        cl_uchar s0;
        cl_uchar s1;
        cl_uchar s2;
        cl_uchar s3;
        cl_uchar s4;
        cl_uchar s5;
        cl_uchar s6;
        cl_uchar s7;
    };
    struct {
        cl_uchar4 lo;
        cl_uchar4 hi;
    };
} cl_uchar8;
#else

typedef union {
    cl_uchar s[8] __attribute__((aligned(8)));
    struct {
        cl_uchar x;
        cl_uchar y;
        cl_uchar z;
        cl_uchar w;
    };
    struct {
        cl_uchar s0;
        cl_uchar s1;
        cl_uchar s2;
        cl_uchar s3;
        cl_uchar s4;
        cl_uchar s5;
        cl_uchar s6;
        cl_uchar s7;
    };
    struct {
        cl_uchar4 lo;
        cl_uchar4 hi;
    };
    __cl_uchar8 v8;
} cl_uchar8;
#endif
#ifndef __x86_64__

typedef union {
    cl_uchar s[16] __attribute__((aligned(16)));
    struct {
        cl_uchar x;
        cl_uchar y;
        cl_uchar z;
        cl_uchar w;
        cl_uchar __spacer4;
        cl_uchar __spacer5;
        cl_uchar __spacer6;
        cl_uchar __spacer7;
        cl_uchar __spacer8;
        cl_uchar __spacer9;
        cl_uchar sa;
        cl_uchar sb;
        cl_uchar sc;
        cl_uchar sd;
        cl_uchar se;
        cl_uchar sf;
    };
    struct {
        cl_uchar s0;
        cl_uchar s1;
        cl_uchar s2;
        cl_uchar s3;
        cl_uchar s4;
        cl_uchar s5;
        cl_uchar s6;
        cl_uchar s7;
        cl_uchar s8;
        cl_uchar s9;
        cl_uchar sA;
        cl_uchar sB;
        cl_uchar sC;
        cl_uchar sD;
        cl_uchar sE;
        cl_uchar sF;
    };
    struct {
        cl_uchar8 lo;
        cl_uchar8 hi;
    };
} cl_uchar16;
#else

typedef union {
    cl_uchar s[16] __attribute__((aligned(16)));
    struct {
        cl_uchar x;
        cl_uchar y;
        cl_uchar z;
        cl_uchar w;
        cl_uchar __spacer4;
        cl_uchar __spacer5;
        cl_uchar __spacer6;
        cl_uchar __spacer7;
        cl_uchar __spacer8;
        cl_uchar __spacer9;
        cl_uchar sa;
        cl_uchar sb;
        cl_uchar sc;
        cl_uchar sd;
        cl_uchar se;
        cl_uchar sf;
    };
    struct {
        cl_uchar s0;
        cl_uchar s1;
        cl_uchar s2;
        cl_uchar s3;
        cl_uchar s4;
        cl_uchar s5;
        cl_uchar s6;
        cl_uchar s7;
        cl_uchar s8;
        cl_uchar s9;
        cl_uchar sA;
        cl_uchar sB;
        cl_uchar sC;
        cl_uchar sD;
        cl_uchar sE;
        cl_uchar sF;
    };
    struct {
        cl_uchar8 lo;
        cl_uchar8 hi;
    };
    __cl_uchar8 v8[2];
    __cl_uchar16 v16;
} cl_uchar16;
#endif

typedef union {
    cl_short s[2] __attribute__((aligned(4)));
    struct {
        cl_short x;
        cl_short y;
    };
    struct {
        cl_short s0;
        cl_short s1;
    };
    struct {
        cl_short lo;
        cl_short hi;
    };
} cl_short2;
#ifndef __x86_64__

typedef union {
    cl_short s[4] __attribute__((aligned(8)));
    struct {
        cl_short x;
        cl_short y;
        cl_short z;
        cl_short w;
    };
    struct {
        cl_short s0;
        cl_short s1;
        cl_short s2;
        cl_short s3;
    };
    struct {
        cl_short2 lo;
        cl_short2 hi;
    };
} cl_short4;
#else

typedef union {
    cl_short s[4] __attribute__((aligned(8)));
    struct {
        cl_short x;
        cl_short y;
        cl_short z;
        cl_short w;
    };
    struct {
        cl_short s0;
        cl_short s1;
        cl_short s2;
        cl_short s3;
    };
    struct {
        cl_short2 lo;
        cl_short2 hi;
    };
    __cl_short4 v4;
} cl_short4;
#endif
typedef cl_short4 cl_short3;
#ifndef __x86_64__

typedef union {
    cl_short s[8] __attribute__((aligned(16)));
    struct {
        cl_short x;
        cl_short y;
        cl_short z;
        cl_short w;
    };
    struct {
        cl_short s0;
        cl_short s1;
        cl_short s2;
        cl_short s3;
        cl_short s4;
        cl_short s5;
        cl_short s6;
        cl_short s7;
    };
    struct {
        cl_short4 lo;
        cl_short4 hi;
    };
} cl_short8;
#else

typedef union {
    cl_short s[8] __attribute__((aligned(16)));
    struct {
        cl_short x;
        cl_short y;
        cl_short z;
        cl_short w;
    };
    struct {
        cl_short s0;
        cl_short s1;
        cl_short s2;
        cl_short s3;
        cl_short s4;
        cl_short s5;
        cl_short s6;
        cl_short s7;
    };
    struct {
        cl_short4 lo;
        cl_short4 hi;
    };
    __cl_short4 v4[2];
    __cl_short8 v8;
} cl_short8;
#endif
#ifndef __x86_64__

typedef union {
    cl_short s[16] __attribute__((aligned(32)));
    struct {
        cl_short x;
        cl_short y;
        cl_short z;
        cl_short w;
        cl_short __spacer4;
        cl_short __spacer5;
        cl_short __spacer6;
        cl_short __spacer7;
        cl_short __spacer8;
        cl_short __spacer9;
        cl_short sa;
        cl_short sb;
        cl_short sc;
        cl_short sd;
        cl_short se;
        cl_short sf;
    };
    struct {
        cl_short s0;
        cl_short s1;
        cl_short s2;
        cl_short s3;
        cl_short s4;
        cl_short s5;
        cl_short s6;
        cl_short s7;
        cl_short s8;
        cl_short s9;
        cl_short sA;
        cl_short sB;
        cl_short sC;
        cl_short sD;
        cl_short sE;
        cl_short sF;
    };
    struct {
        cl_short8 lo;
        cl_short8 hi;
    };
} cl_short16;
#else

typedef union {
    cl_short s[16] __attribute__((aligned(32)));
    struct {
        cl_short x;
        cl_short y;
        cl_short z;
        cl_short w;
        cl_short __spacer4;
        cl_short __spacer5;
        cl_short __spacer6;
        cl_short __spacer7;
        cl_short __spacer8;
        cl_short __spacer9;
        cl_short sa;
        cl_short sb;
        cl_short sc;
        cl_short sd;
        cl_short se;
        cl_short sf;
    };
    struct {
        cl_short s0;
        cl_short s1;
        cl_short s2;
        cl_short s3;
        cl_short s4;
        cl_short s5;
        cl_short s6;
        cl_short s7;
        cl_short s8;
        cl_short s9;
        cl_short sA;
        cl_short sB;
        cl_short sC;
        cl_short sD;
        cl_short sE;
        cl_short sF;
    };
    struct {
        cl_short8 lo;
        cl_short8 hi;
    };
    __cl_short4 v4[4];
    __cl_short8 v8[2];
} cl_short16;
#endif

typedef union {
    cl_ushort s[2] __attribute__((aligned(4)));
    struct {
        cl_ushort x;
        cl_ushort y;
    };
    struct {
        cl_ushort s0;
        cl_ushort s1;
    };
    struct {
        cl_ushort lo;
        cl_ushort hi;
    };
} cl_ushort2;
#ifndef __x86_64__

typedef union {
    cl_ushort s[4] __attribute__((aligned(8)));
    struct {
        cl_ushort x;
        cl_ushort y;
        cl_ushort z;
        cl_ushort w;
    };
    struct {
        cl_ushort s0;
        cl_ushort s1;
        cl_ushort s2;
        cl_ushort s3;
    };
    struct {
        cl_ushort2 lo;
        cl_ushort2 hi;
    };
} cl_ushort4;
#else

typedef union {
    cl_ushort s[4] __attribute__((aligned(8)));
    struct {
        cl_ushort x;
        cl_ushort y;
        cl_ushort z;
        cl_ushort w;
    };
    struct {
        cl_ushort s0;
        cl_ushort s1;
        cl_ushort s2;
        cl_ushort s3;
    };
    struct {
        cl_ushort2 lo;
        cl_ushort2 hi;
    };
    __cl_ushort4 v4;
} cl_ushort4;
#endif
typedef cl_ushort4 cl_ushort3;
#ifndef __x86_64__

typedef union {
    cl_ushort s[8] __attribute__((aligned(16)));
    struct {
        cl_ushort x;
        cl_ushort y;
        cl_ushort z;
        cl_ushort w;
    };
    struct {
        cl_ushort s0;
        cl_ushort s1;
        cl_ushort s2;
        cl_ushort s3;
        cl_ushort s4;
        cl_ushort s5;
        cl_ushort s6;
        cl_ushort s7;
    };
    struct {
        cl_ushort4 lo;
        cl_ushort4 hi;
    };
} cl_ushort8;
#else

typedef union {
    cl_ushort s[8] __attribute__((aligned(16)));
    struct {
        cl_ushort x;
        cl_ushort y;
        cl_ushort z;
        cl_ushort w;
    };
    struct {
        cl_ushort s0;
        cl_ushort s1;
        cl_ushort s2;
        cl_ushort s3;
        cl_ushort s4;
        cl_ushort s5;
        cl_ushort s6;
        cl_ushort s7;
    };
    struct {
        cl_ushort4 lo;
        cl_ushort4 hi;
    };
    __cl_ushort4 v4[2];
    __cl_ushort8 v8;
} cl_ushort8;
#endif
#ifndef __x86_64__

typedef union {
    cl_ushort s[16] __attribute__((aligned(32)));
    struct {
        cl_ushort x;
        cl_ushort y;
        cl_ushort z;
        cl_ushort w;
        cl_ushort __spacer4;
        cl_ushort __spacer5;
        cl_ushort __spacer6;
        cl_ushort __spacer7;
        cl_ushort __spacer8;
        cl_ushort __spacer9;
        cl_ushort sa;
        cl_ushort sb;
        cl_ushort sc;
        cl_ushort sd;
        cl_ushort se;
        cl_ushort sf;
    };
    struct {
        cl_ushort s0;
        cl_ushort s1;
        cl_ushort s2;
        cl_ushort s3;
        cl_ushort s4;
        cl_ushort s5;
        cl_ushort s6;
        cl_ushort s7;
        cl_ushort s8;
        cl_ushort s9;
        cl_ushort sA;
        cl_ushort sB;
        cl_ushort sC;
        cl_ushort sD;
        cl_ushort sE;
        cl_ushort sF;
    };
    struct {
        cl_ushort8 lo;
        cl_ushort8 hi;
    };
} cl_ushort16;
#else

typedef union {
    cl_ushort s[16] __attribute__((aligned(32)));
    struct {
        cl_ushort x;
        cl_ushort y;
        cl_ushort z;
        cl_ushort w;
        cl_ushort __spacer4;
        cl_ushort __spacer5;
        cl_ushort __spacer6;
        cl_ushort __spacer7;
        cl_ushort __spacer8;
        cl_ushort __spacer9;
        cl_ushort sa;
        cl_ushort sb;
        cl_ushort sc;
        cl_ushort sd;
        cl_ushort se;
        cl_ushort sf;
    };
    struct {
        cl_ushort s0;
        cl_ushort s1;
        cl_ushort s2;
        cl_ushort s3;
        cl_ushort s4;
        cl_ushort s5;
        cl_ushort s6;
        cl_ushort s7;
        cl_ushort s8;
        cl_ushort s9;
        cl_ushort sA;
        cl_ushort sB;
        cl_ushort sC;
        cl_ushort sD;
        cl_ushort sE;
        cl_ushort sF;
    };
    struct {
        cl_ushort8 lo;
        cl_ushort8 hi;
    };
    __cl_ushort4 v4[4];
    __cl_ushort8 v8[2];
} cl_ushort16;
#endif
#ifndef __x86_64__

typedef union {
    cl_int s[2] __attribute__((aligned(8)));
    struct {
        cl_int x;
        cl_int y;
    };
    struct {
        cl_int s0;
        cl_int s1;
    };
    struct {
        cl_int lo;
        cl_int hi;
    };
} cl_int2;
#else

typedef union {
    cl_int s[2] __attribute__((aligned(8)));
    struct {
        cl_int x;
        cl_int y;
    };
    struct {
        cl_int s0;
        cl_int s1;
    };
    struct {
        cl_int lo;
        cl_int hi;
    };
    __cl_int2 v2;
} cl_int2;
#endif
#ifndef __x86_64__

typedef union {
    cl_int s[4] __attribute__((aligned(16)));
    struct {
        cl_int x;
        cl_int y;
        cl_int z;
        cl_int w;
    };
    struct {
        cl_int s0;
        cl_int s1;
        cl_int s2;
        cl_int s3;
    };
    struct {
        cl_int2 lo;
        cl_int2 hi;
    };
} cl_int4;
#else

typedef union {
    cl_int s[4] __attribute__((aligned(16)));
    struct {
        cl_int x;
        cl_int y;
        cl_int z;
        cl_int w;
    };
    struct {
        cl_int s0;
        cl_int s1;
        cl_int s2;
        cl_int s3;
    };
    struct {
        cl_int2 lo;
        cl_int2 hi;
    };
    __cl_int2 v2[2];
    __cl_int4 v4;
} cl_int4;
#endif
typedef cl_int4 cl_int3;
#ifndef __x86_64__

typedef union {
    cl_int s[8] __attribute__((aligned(32)));
    struct {
        cl_int x;
        cl_int y;
        cl_int z;
        cl_int w;
    };
    struct {
        cl_int s0;
        cl_int s1;
        cl_int s2;
        cl_int s3;
        cl_int s4;
        cl_int s5;
        cl_int s6;
        cl_int s7;
    };
    struct {
        cl_int4 lo;
        cl_int4 hi;
    };
} cl_int8;
#else

typedef union {
    cl_int s[8] __attribute__((aligned(32)));
    struct {
        cl_int x;
        cl_int y;
        cl_int z;
        cl_int w;
    };
    struct {
        cl_int s0;
        cl_int s1;
        cl_int s2;
        cl_int s3;
        cl_int s4;
        cl_int s5;
        cl_int s6;
        cl_int s7;
    };
    struct {
        cl_int4 lo;
        cl_int4 hi;
    };
    __cl_int2 v2[4];
    __cl_int4 v4[2];
} cl_int8;
#endif
#ifndef __x86_64__

typedef union {
    cl_int s[16] __attribute__((aligned(64)));
    struct {
        cl_int x;
        cl_int y;
        cl_int z;
        cl_int w;
        cl_int __spacer4;
        cl_int __spacer5;
        cl_int __spacer6;
        cl_int __spacer7;
        cl_int __spacer8;
        cl_int __spacer9;
        cl_int sa;
        cl_int sb;
        cl_int sc;
        cl_int sd;
        cl_int se;
        cl_int sf;
    };
    struct {
        cl_int s0;
        cl_int s1;
        cl_int s2;
        cl_int s3;
        cl_int s4;
        cl_int s5;
        cl_int s6;
        cl_int s7;
        cl_int s8;
        cl_int s9;
        cl_int sA;
        cl_int sB;
        cl_int sC;
        cl_int sD;
        cl_int sE;
        cl_int sF;
    };
    struct {
        cl_int8 lo;
        cl_int8 hi;
    };
} cl_int16;
#else

typedef union {
    cl_int s[16] __attribute__((aligned(64)));
    struct {
        cl_int x;
        cl_int y;
        cl_int z;
        cl_int w;
        cl_int __spacer4;
        cl_int __spacer5;
        cl_int __spacer6;
        cl_int __spacer7;
        cl_int __spacer8;
        cl_int __spacer9;
        cl_int sa;
        cl_int sb;
        cl_int sc;
        cl_int sd;
        cl_int se;
        cl_int sf;
    };
    struct {
        cl_int s0;
        cl_int s1;
        cl_int s2;
        cl_int s3;
        cl_int s4;
        cl_int s5;
        cl_int s6;
        cl_int s7;
        cl_int s8;
        cl_int s9;
        cl_int sA;
        cl_int sB;
        cl_int sC;
        cl_int sD;
        cl_int sE;
        cl_int sF;
    };
    struct {
        cl_int8 lo;
        cl_int8 hi;
    };
    __cl_int2 v2[8];
    __cl_int4 v4[4];
} cl_int16;
#endif
#ifndef __x86_64__

typedef union {
    cl_uint s[2] __attribute__((aligned(8)));
    struct {
        cl_uint x;
        cl_uint y;
    };
    struct {
        cl_uint s0;
        cl_uint s1;
    };
    struct {
        cl_uint lo;
        cl_uint hi;
    };
} cl_uint2;
#else

typedef union {
    cl_uint s[2] __attribute__((aligned(8)));
    struct {
        cl_uint x;
        cl_uint y;
    };
    struct {
        cl_uint s0;
        cl_uint s1;
    };
    struct {
        cl_uint lo;
        cl_uint hi;
    };
    __cl_uint2 v2;
} cl_uint2;
#endif
#ifndef __x86_64__

typedef union {
    cl_uint s[4] __attribute__((aligned(16)));
    struct {
        cl_uint x;
        cl_uint y;
        cl_uint z;
        cl_uint w;
    };
    struct {
        cl_uint s0;
        cl_uint s1;
        cl_uint s2;
        cl_uint s3;
    };
    struct {
        cl_uint2 lo;
        cl_uint2 hi;
    };
} cl_uint4;
#else

typedef union {
    cl_uint s[4] __attribute__((aligned(16)));
    struct {
        cl_uint x;
        cl_uint y;
        cl_uint z;
        cl_uint w;
    };
    struct {
        cl_uint s0;
        cl_uint s1;
        cl_uint s2;
        cl_uint s3;
    };
    struct {
        cl_uint2 lo;
        cl_uint2 hi;
    };
    __cl_uint2 v2[2];
    __cl_uint4 v4;
} cl_uint4;
#endif
typedef cl_uint4 cl_uint3;
#ifndef __x86_64__

typedef union {
    cl_uint s[8] __attribute__((aligned(32)));
    struct {
        cl_uint x;
        cl_uint y;
        cl_uint z;
        cl_uint w;
    };
    struct {
        cl_uint s0;
        cl_uint s1;
        cl_uint s2;
        cl_uint s3;
        cl_uint s4;
        cl_uint s5;
        cl_uint s6;
        cl_uint s7;
    };
    struct {
        cl_uint4 lo;
        cl_uint4 hi;
    };
} cl_uint8;
#else

typedef union {
    cl_uint s[8] __attribute__((aligned(32)));
    struct {
        cl_uint x;
        cl_uint y;
        cl_uint z;
        cl_uint w;
    };
    struct {
        cl_uint s0;
        cl_uint s1;
        cl_uint s2;
        cl_uint s3;
        cl_uint s4;
        cl_uint s5;
        cl_uint s6;
        cl_uint s7;
    };
    struct {
        cl_uint4 lo;
        cl_uint4 hi;
    };
    __cl_uint2 v2[4];
    __cl_uint4 v4[2];
} cl_uint8;
#endif
#ifndef __x86_64__

typedef union {
    cl_uint s[16] __attribute__((aligned(64)));
    struct {
        cl_uint x;
        cl_uint y;
        cl_uint z;
        cl_uint w;
        cl_uint __spacer4;
        cl_uint __spacer5;
        cl_uint __spacer6;
        cl_uint __spacer7;
        cl_uint __spacer8;
        cl_uint __spacer9;
        cl_uint sa;
        cl_uint sb;
        cl_uint sc;
        cl_uint sd;
        cl_uint se;
        cl_uint sf;
    };
    struct {
        cl_uint s0;
        cl_uint s1;
        cl_uint s2;
        cl_uint s3;
        cl_uint s4;
        cl_uint s5;
        cl_uint s6;
        cl_uint s7;
        cl_uint s8;
        cl_uint s9;
        cl_uint sA;
        cl_uint sB;
        cl_uint sC;
        cl_uint sD;
        cl_uint sE;
        cl_uint sF;
    };
    struct {
        cl_uint8 lo;
        cl_uint8 hi;
    };
} cl_uint16;
#else

typedef union {
    cl_uint s[16] __attribute__((aligned(64)));
    struct {
        cl_uint x;
        cl_uint y;
        cl_uint z;
        cl_uint w;
        cl_uint __spacer4;
        cl_uint __spacer5;
        cl_uint __spacer6;
        cl_uint __spacer7;
        cl_uint __spacer8;
        cl_uint __spacer9;
        cl_uint sa;
        cl_uint sb;
        cl_uint sc;
        cl_uint sd;
        cl_uint se;
        cl_uint sf;
    };
    struct {
        cl_uint s0;
        cl_uint s1;
        cl_uint s2;
        cl_uint s3;
        cl_uint s4;
        cl_uint s5;
        cl_uint s6;
        cl_uint s7;
        cl_uint s8;
        cl_uint s9;
        cl_uint sA;
        cl_uint sB;
        cl_uint sC;
        cl_uint sD;
        cl_uint sE;
        cl_uint sF;
    };
    struct {
        cl_uint8 lo;
        cl_uint8 hi;
    };
    __cl_uint2 v2[8];
    __cl_uint4 v4[4];
} cl_uint16;
#endif
#ifndef __x86_64__

typedef union {
    cl_long s[2] __attribute__((aligned(16)));
    struct {
        cl_long x;
        cl_long y;
    };
    struct {
        cl_long s0;
        cl_long s1;
    };
    struct {
        cl_long lo;
        cl_long hi;
    };
} cl_long2;
#else

typedef union {
    cl_long s[2] __attribute__((aligned(16)));
    struct {
        cl_long x;
        cl_long y;
    };
    struct {
        cl_long s0;
        cl_long s1;
    };
    struct {
        cl_long lo;
        cl_long hi;
    };
    __cl_long2 v2;
} cl_long2;
#endif
#ifndef __x86_64__

typedef union {
    cl_long s[4] __attribute__((aligned(32)));
    struct {
        cl_long x;
        cl_long y;
        cl_long z;
        cl_long w;
    };
    struct {
        cl_long s0;
        cl_long s1;
        cl_long s2;
        cl_long s3;
    };
    struct {
        cl_long2 lo;
        cl_long2 hi;
    };
} cl_long4;
#else

typedef union {
    cl_long s[4] __attribute__((aligned(32)));
    struct {
        cl_long x;
        cl_long y;
        cl_long z;
        cl_long w;
    };
    struct {
        cl_long s0;
        cl_long s1;
        cl_long s2;
        cl_long s3;
    };
    struct {
        cl_long2 lo;
        cl_long2 hi;
    };
    __cl_long2 v2[2];
} cl_long4;
#endif
typedef cl_long4 cl_long3;
#ifndef __x86_64__

typedef union {
    cl_long s[8] __attribute__((aligned(64)));
    struct {
        cl_long x;
        cl_long y;
        cl_long z;
        cl_long w;
    };
    struct {
        cl_long s0;
        cl_long s1;
        cl_long s2;
        cl_long s3;
        cl_long s4;
        cl_long s5;
        cl_long s6;
        cl_long s7;
    };
    struct {
        cl_long4 lo;
        cl_long4 hi;
    };
} cl_long8;
#else

typedef union {
    cl_long s[8] __attribute__((aligned(64)));
    struct {
        cl_long x;
        cl_long y;
        cl_long z;
        cl_long w;
    };
    struct {
        cl_long s0;
        cl_long s1;
        cl_long s2;
        cl_long s3;
        cl_long s4;
        cl_long s5;
        cl_long s6;
        cl_long s7;
    };
    struct {
        cl_long4 lo;
        cl_long4 hi;
    };
    __cl_long2 v2[4];
} cl_long8;
#endif
#ifndef __x86_64__

typedef union {
    cl_long s[16] __attribute__((aligned(128)));
    struct {
        cl_long x;
        cl_long y;
        cl_long z;
        cl_long w;
        cl_long __spacer4;
        cl_long __spacer5;
        cl_long __spacer6;
        cl_long __spacer7;
        cl_long __spacer8;
        cl_long __spacer9;
        cl_long sa;
        cl_long sb;
        cl_long sc;
        cl_long sd;
        cl_long se;
        cl_long sf;
    };
    struct {
        cl_long s0;
        cl_long s1;
        cl_long s2;
        cl_long s3;
        cl_long s4;
        cl_long s5;
        cl_long s6;
        cl_long s7;
        cl_long s8;
        cl_long s9;
        cl_long sA;
        cl_long sB;
        cl_long sC;
        cl_long sD;
        cl_long sE;
        cl_long sF;
    };
    struct {
        cl_long8 lo;
        cl_long8 hi;
    };
} cl_long16;
#else

typedef union {
    cl_long s[16] __attribute__((aligned(128)));
    struct {
        cl_long x;
        cl_long y;
        cl_long z;
        cl_long w;
        cl_long __spacer4;
        cl_long __spacer5;
        cl_long __spacer6;
        cl_long __spacer7;
        cl_long __spacer8;
        cl_long __spacer9;
        cl_long sa;
        cl_long sb;
        cl_long sc;
        cl_long sd;
        cl_long se;
        cl_long sf;
    };
    struct {
        cl_long s0;
        cl_long s1;
        cl_long s2;
        cl_long s3;
        cl_long s4;
        cl_long s5;
        cl_long s6;
        cl_long s7;
        cl_long s8;
        cl_long s9;
        cl_long sA;
        cl_long sB;
        cl_long sC;
        cl_long sD;
        cl_long sE;
        cl_long sF;
    };
    struct {
        cl_long8 lo;
        cl_long8 hi;
    };
    __cl_long2 v2[8];
} cl_long16;
#endif
#ifndef __x86_64__

typedef union {
    cl_ulong s[2] __attribute__((aligned(16)));
    struct {
        cl_ulong x;
        cl_ulong y;
    };
    struct {
        cl_ulong s0;
        cl_ulong s1;
    };
    struct {
        cl_ulong lo;
        cl_ulong hi;
    };
} cl_ulong2;
#else

typedef union {
    cl_ulong s[2] __attribute__((aligned(16)));
    struct {
        cl_ulong x;
        cl_ulong y;
    };
    struct {
        cl_ulong s0;
        cl_ulong s1;
    };
    struct {
        cl_ulong lo;
        cl_ulong hi;
    };
    __cl_ulong2 v2;
} cl_ulong2;
#endif
#ifndef __x86_64__

typedef union {
    cl_ulong s[4] __attribute__((aligned(32)));
    struct {
        cl_ulong x;
        cl_ulong y;
        cl_ulong z;
        cl_ulong w;
    };
    struct {
        cl_ulong s0;
        cl_ulong s1;
        cl_ulong s2;
        cl_ulong s3;
    };
    struct {
        cl_ulong2 lo;
        cl_ulong2 hi;
    };
} cl_ulong4;
#else

typedef union {
    cl_ulong s[4] __attribute__((aligned(32)));
    struct {
        cl_ulong x;
        cl_ulong y;
        cl_ulong z;
        cl_ulong w;
    };
    struct {
        cl_ulong s0;
        cl_ulong s1;
        cl_ulong s2;
        cl_ulong s3;
    };
    struct {
        cl_ulong2 lo;
        cl_ulong2 hi;
    };
    __cl_ulong2 v2[2];
} cl_ulong4;
#endif
typedef cl_ulong4 cl_ulong3;
#ifndef __x86_64__

typedef union {
    cl_ulong s[8] __attribute__((aligned(64)));
    struct {
        cl_ulong x;
        cl_ulong y;
        cl_ulong z;
        cl_ulong w;
    };
    struct {
        cl_ulong s0;
        cl_ulong s1;
        cl_ulong s2;
        cl_ulong s3;
        cl_ulong s4;
        cl_ulong s5;
        cl_ulong s6;
        cl_ulong s7;
    };
    struct {
        cl_ulong4 lo;
        cl_ulong4 hi;
    };
} cl_ulong8;
#else

typedef union {
    cl_ulong s[8] __attribute__((aligned(64)));
    struct {
        cl_ulong x;
        cl_ulong y;
        cl_ulong z;
        cl_ulong w;
    };
    struct {
        cl_ulong s0;
        cl_ulong s1;
        cl_ulong s2;
        cl_ulong s3;
        cl_ulong s4;
        cl_ulong s5;
        cl_ulong s6;
        cl_ulong s7;
    };
    struct {
        cl_ulong4 lo;
        cl_ulong4 hi;
    };
    __cl_ulong2 v2[4];
} cl_ulong8;
#endif
#ifndef __x86_64__

typedef union {
    cl_ulong s[16] __attribute__((aligned(128)));
    struct {
        cl_ulong x;
        cl_ulong y;
        cl_ulong z;
        cl_ulong w;
        cl_ulong __spacer4;
        cl_ulong __spacer5;
        cl_ulong __spacer6;
        cl_ulong __spacer7;
        cl_ulong __spacer8;
        cl_ulong __spacer9;
        cl_ulong sa;
        cl_ulong sb;
        cl_ulong sc;
        cl_ulong sd;
        cl_ulong se;
        cl_ulong sf;
    };
    struct {
        cl_ulong s0;
        cl_ulong s1;
        cl_ulong s2;
        cl_ulong s3;
        cl_ulong s4;
        cl_ulong s5;
        cl_ulong s6;
        cl_ulong s7;
        cl_ulong s8;
        cl_ulong s9;
        cl_ulong sA;
        cl_ulong sB;
        cl_ulong sC;
        cl_ulong sD;
        cl_ulong sE;
        cl_ulong sF;
    };
    struct {
        cl_ulong8 lo;
        cl_ulong8 hi;
    };
} cl_ulong16;
#else

typedef union {
    cl_ulong s[16] __attribute__((aligned(128)));
    struct {
        cl_ulong x;
        cl_ulong y;
        cl_ulong z;
        cl_ulong w;
        cl_ulong __spacer4;
        cl_ulong __spacer5;
        cl_ulong __spacer6;
        cl_ulong __spacer7;
        cl_ulong __spacer8;
        cl_ulong __spacer9;
        cl_ulong sa;
        cl_ulong sb;
        cl_ulong sc;
        cl_ulong sd;
        cl_ulong se;
        cl_ulong sf;
    };
    struct {
        cl_ulong s0;
        cl_ulong s1;
        cl_ulong s2;
        cl_ulong s3;
        cl_ulong s4;
        cl_ulong s5;
        cl_ulong s6;
        cl_ulong s7;
        cl_ulong s8;
        cl_ulong s9;
        cl_ulong sA;
        cl_ulong sB;
        cl_ulong sC;
        cl_ulong sD;
        cl_ulong sE;
        cl_ulong sF;
    };
    struct {
        cl_ulong8 lo;
        cl_ulong8 hi;
    };
    __cl_ulong2 v2[8];
} cl_ulong16;
#endif

typedef union {
    cl_float s[2] __attribute__((aligned(8)));
    struct {
        cl_float x;
        cl_float y;
    };
    struct {
        cl_float s0;
        cl_float s1;
    };
    struct {
        cl_float lo;
        cl_float hi;
    };
} cl_float2;
#ifndef __x86_64__

typedef union {
    cl_float s[4] __attribute__((aligned(16)));
    struct {
        cl_float x;
        cl_float y;
        cl_float z;
        cl_float w;
    };
    struct {
        cl_float s0;
        cl_float s1;
        cl_float s2;
        cl_float s3;
    };
    struct {
        cl_float2 lo;
        cl_float2 hi;
    };
} cl_float4;
#else

typedef union {
    cl_float s[4] __attribute__((aligned(16)));
    struct {
        cl_float x;
        cl_float y;
        cl_float z;
        cl_float w;
    };
    struct {
        cl_float s0;
        cl_float s1;
        cl_float s2;
        cl_float s3;
    };
    struct {
        cl_float2 lo;
        cl_float2 hi;
    };
    __cl_float4 v4;
} cl_float4;
#endif
typedef cl_float4 cl_float3;
#ifndef __x86_64__

typedef union {
    cl_float s[8] __attribute__((aligned(32)));
    struct {
        cl_float x;
        cl_float y;
        cl_float z;
        cl_float w;
    };
    struct {
        cl_float s0;
        cl_float s1;
        cl_float s2;
        cl_float s3;
        cl_float s4;
        cl_float s5;
        cl_float s6;
        cl_float s7;
    };
    struct {
        cl_float4 lo;
        cl_float4 hi;
    };
} cl_float8;
#else

typedef union {
    cl_float s[8] __attribute__((aligned(32)));
    struct {
        cl_float x;
        cl_float y;
        cl_float z;
        cl_float w;
    };
    struct {
        cl_float s0;
        cl_float s1;
        cl_float s2;
        cl_float s3;
        cl_float s4;
        cl_float s5;
        cl_float s6;
        cl_float s7;
    };
    struct {
        cl_float4 lo;
        cl_float4 hi;
    };
    __cl_float4 v4[2];
} cl_float8;
#endif
#ifndef __x86_64__

typedef union {
    cl_float s[16] __attribute__((aligned(64)));
    struct {
        cl_float x;
        cl_float y;
        cl_float z;
        cl_float w;
        cl_float __spacer4;
        cl_float __spacer5;
        cl_float __spacer6;
        cl_float __spacer7;
        cl_float __spacer8;
        cl_float __spacer9;
        cl_float sa;
        cl_float sb;
        cl_float sc;
        cl_float sd;
        cl_float se;
        cl_float sf;
    };
    struct {
        cl_float s0;
        cl_float s1;
        cl_float s2;
        cl_float s3;
        cl_float s4;
        cl_float s5;
        cl_float s6;
        cl_float s7;
        cl_float s8;
        cl_float s9;
        cl_float sA;
        cl_float sB;
        cl_float sC;
        cl_float sD;
        cl_float sE;
        cl_float sF;
    };
    struct {
        cl_float8 lo;
        cl_float8 hi;
    };
} cl_float16;
#else

typedef union {
    cl_float s[16] __attribute__((aligned(64)));
    struct {
        cl_float x;
        cl_float y;
        cl_float z;
        cl_float w;
        cl_float __spacer4;
        cl_float __spacer5;
        cl_float __spacer6;
        cl_float __spacer7;
        cl_float __spacer8;
        cl_float __spacer9;
        cl_float sa;
        cl_float sb;
        cl_float sc;
        cl_float sd;
        cl_float se;
        cl_float sf;
    };
    struct {
        cl_float s0;
        cl_float s1;
        cl_float s2;
        cl_float s3;
        cl_float s4;
        cl_float s5;
        cl_float s6;
        cl_float s7;
        cl_float s8;
        cl_float s9;
        cl_float sA;
        cl_float sB;
        cl_float sC;
        cl_float sD;
        cl_float sE;
        cl_float sF;
    };
    struct {
        cl_float8 lo;
        cl_float8 hi;
    };
    __cl_float4 v4[4];
} cl_float16;
#endif
#ifndef __x86_64__

typedef union {
    cl_double s[2] __attribute__((aligned(16)));
    struct {
        cl_double x;
        cl_double y;
    };
    struct {
        cl_double s0;
        cl_double s1;
    };
    struct {
        cl_double lo;
        cl_double hi;
    };
} cl_double2;
#else

typedef union {
    cl_double s[2] __attribute__((aligned(16)));
    struct {
        cl_double x;
        cl_double y;
    };
    struct {
        cl_double s0;
        cl_double s1;
    };
    struct {
        cl_double lo;
        cl_double hi;
    };
    __cl_double2 v2;
} cl_double2;
#endif
#ifndef __x86_64__

typedef union {
    cl_double s[4] __attribute__((aligned(32)));
    struct {
        cl_double x;
        cl_double y;
        cl_double z;
        cl_double w;
    };
    struct {
        cl_double s0;
        cl_double s1;
        cl_double s2;
        cl_double s3;
    };
    struct {
        cl_double2 lo;
        cl_double2 hi;
    };
} cl_double4;
#else

typedef union {
    cl_double s[4] __attribute__((aligned(32)));
    struct {
        cl_double x;
        cl_double y;
        cl_double z;
        cl_double w;
    };
    struct {
        cl_double s0;
        cl_double s1;
        cl_double s2;
        cl_double s3;
    };
    struct {
        cl_double2 lo;
        cl_double2 hi;
    };
    __cl_double2 v2[2];
} cl_double4;
#endif
typedef cl_double4 cl_double3;
#ifndef __x86_64__

typedef union {
    cl_double s[8] __attribute__((aligned(64)));
    struct {
        cl_double x;
        cl_double y;
        cl_double z;
        cl_double w;
    };
    struct {
        cl_double s0;
        cl_double s1;
        cl_double s2;
        cl_double s3;
        cl_double s4;
        cl_double s5;
        cl_double s6;
        cl_double s7;
    };
    struct {
        cl_double4 lo;
        cl_double4 hi;
    };
} cl_double8;
#else

typedef union {
    cl_double s[8] __attribute__((aligned(64)));
    struct {
        cl_double x;
        cl_double y;
        cl_double z;
        cl_double w;
    };
    struct {
        cl_double s0;
        cl_double s1;
        cl_double s2;
        cl_double s3;
        cl_double s4;
        cl_double s5;
        cl_double s6;
        cl_double s7;
    };
    struct {
        cl_double4 lo;
        cl_double4 hi;
    };
    __cl_double2 v2[4];
} cl_double8;
#endif
#ifndef __x86_64__

typedef union {
    cl_double s[16] __attribute__((aligned(128)));
    struct {
        cl_double x;
        cl_double y;
        cl_double z;
        cl_double w;
        cl_double __spacer4;
        cl_double __spacer5;
        cl_double __spacer6;
        cl_double __spacer7;
        cl_double __spacer8;
        cl_double __spacer9;
        cl_double sa;
        cl_double sb;
        cl_double sc;
        cl_double sd;
        cl_double se;
        cl_double sf;
    };
    struct {
        cl_double s0;
        cl_double s1;
        cl_double s2;
        cl_double s3;
        cl_double s4;
        cl_double s5;
        cl_double s6;
        cl_double s7;
        cl_double s8;
        cl_double s9;
        cl_double sA;
        cl_double sB;
        cl_double sC;
        cl_double sD;
        cl_double sE;
        cl_double sF;
    };
    struct {
        cl_double8 lo;
        cl_double8 hi;
    };
} cl_double16;
#else

typedef union {
    cl_double s[16] __attribute__((aligned(128)));
    struct {
        cl_double x;
        cl_double y;
        cl_double z;
        cl_double w;
        cl_double __spacer4;
        cl_double __spacer5;
        cl_double __spacer6;
        cl_double __spacer7;
        cl_double __spacer8;
        cl_double __spacer9;
        cl_double sa;
        cl_double sb;
        cl_double sc;
        cl_double sd;
        cl_double se;
        cl_double sf;
    };
    struct {
        cl_double s0;
        cl_double s1;
        cl_double s2;
        cl_double s3;
        cl_double s4;
        cl_double s5;
        cl_double s6;
        cl_double s7;
        cl_double s8;
        cl_double s9;
        cl_double sA;
        cl_double sB;
        cl_double sC;
        cl_double sD;
        cl_double sE;
        cl_double sF;
    };
    struct {
        cl_double8 lo;
        cl_double8 hi;
    };
    __cl_double2 v2[8];
} cl_double16;
#endif
