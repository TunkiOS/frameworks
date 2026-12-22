#pragma once
#include <os/availability.h>
#include <os/availability.h>
#ifdef __x86_64__
#include <immintrin.h>

typedef __attribute__((__vector_size__(4 * sizeof(float)))) float vFloat;

#define __VECLIBTYPES_VDOUBLE__ 1

typedef __attribute__((__vector_size__(16 * sizeof(unsigned char)))) unsigned char vUInt8;
typedef __attribute__((__vector_size__(16 * sizeof(char)))) char vSInt8;
typedef __attribute__((__vector_size__(8 * sizeof(unsigned short)))) unsigned short vUInt16;
typedef __attribute__((__vector_size__(8 * sizeof(short)))) short vSInt16;
typedef __attribute__((__vector_size__(4 * sizeof(unsigned int)))) unsigned int vUInt32;
typedef __attribute__((__vector_size__(4 * sizeof(int)))) int vSInt32;
typedef __attribute__((__vector_size__(4 * sizeof(unsigned int)))) unsigned int vBool32;
typedef __attribute__((__vector_size__(2 * sizeof(unsigned long long)))) unsigned long long vUInt64;
typedef __attribute__((__vector_size__(2 * sizeof(long long)))) long long vSInt64;
typedef __attribute__((__vector_size__(2 * sizeof(double)))) double vDouble;
#else

#ifdef __ARM_NEON
#include <arm_neon.h>
#endif

typedef __attribute__((__vector_size__(16 * sizeof(unsigned char)))) unsigned char vUInt8 __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(16 * sizeof(signed char)))) signed char vSInt8 __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(8 * sizeof(unsigned short)))) unsigned short vUInt16 __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(8 * sizeof(short)))) short vSInt16 __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(4 * sizeof(unsigned int)))) unsigned int vUInt32 __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(4 * sizeof(int)))) int vSInt32 __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(2 * sizeof(unsigned long long)))) unsigned long long vUInt64 __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(2 * sizeof(long long)))) long long vSInt64 __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(4 * sizeof(float)))) float vFloat __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(4 * sizeof(float)))) float vFloatPacked __attribute__((aligned(4)));
typedef __attribute__((__vector_size__(2 * sizeof(double)))) double vDouble __attribute__((aligned(16)));
typedef __attribute__((__vector_size__(4 * sizeof(unsigned int)))) unsigned int vBool32 __attribute__((aligned(16)));
#endif
