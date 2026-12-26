/*
 * Byte order as NeXTSTEP's programs wrote it: <libkern/OSByteOrder.h>'s
 * operations for the C types short, int, long, long long, float and double.
 * A swapped float or double is kept in an integer, since its bits may be no
 * number. The machine is little-endian.
 */
#ifndef _SYSROOT_ARCHITECTURE_BYTE_ORDER_H
#define _SYSROOT_ARCHITECTURE_BYTE_ORDER_H

#include <libkern/OSByteOrder.h>

typedef unsigned long NXSwappedFloat;
typedef unsigned long long NXSwappedDouble;

enum NXByteOrder {
    NX_UnknownByteOrder,
    NX_LittleEndian,
    NX_BigEndian
};
static __inline__ enum NXByteOrder NXHostByteOrder(void) {
    return NX_LittleEndian;
}

/* The bits of a number, and the number of some bits. */
static __inline__ NXSwappedFloat NXConvertHostFloatToSwapped(float value) {
    __uint32_t bits;
    __builtin_memcpy(&bits, &value, sizeof bits);
    return bits;
}
static __inline__ float NXConvertSwappedFloatToHost(NXSwappedFloat value) {
    __uint32_t bits = (__uint32_t)value;
    float number;
    __builtin_memcpy(&number, &bits, sizeof number);
    return number;
}
static __inline__ NXSwappedDouble NXConvertHostDoubleToSwapped(double value) {
    NXSwappedDouble bits;
    __builtin_memcpy(&bits, &value, sizeof bits);
    return bits;
}
static __inline__ double NXConvertSwappedDoubleToHost(NXSwappedDouble value) {
    double number;
    __builtin_memcpy(&number, &value, sizeof number);
    return number;
}

/* Swapping. */
static __inline__ unsigned short NXSwapShort(unsigned short value) {
    return OSSwapInt16(value);
}
static __inline__ unsigned int NXSwapInt(unsigned int value) {
    return OSSwapInt32(value);
}
/* QUIRK: a long is taken to have 32 bits, as it had on NeXT's machines: the
 * upper half is lost, here and in the conversions of a long below, also in
 * those that do not swap. Observed on macOS 27.0; Sysroot/Tests/libc.c. */
static __inline__ unsigned long NXSwapLong(unsigned long value) {
    return OSSwapInt32((__uint32_t)value);
}
static __inline__ unsigned long long NXSwapLongLong(unsigned long long value) {
    return OSSwapInt64(value);
}
static __inline__ NXSwappedFloat NXSwapFloat(NXSwappedFloat value) {
    return OSSwapInt32(value);
}
static __inline__ NXSwappedDouble NXSwapDouble(NXSwappedDouble value) {
    return OSSwapInt64(value);
}

/* To and from big-endian, which swaps, and little-endian, which does not. */
#define _SYSROOT_NX_INTEGER(Name, type, kept)                                                       \
    static __inline__ type NXSwapHost##Name##ToBig(type value) { return NXSwap##Name(value); }      \
    static __inline__ type NXSwapBig##Name##ToHost(type value) { return NXSwap##Name(value); }      \
    static __inline__ type NXSwapHost##Name##ToLittle(type value) { return (kept)value; }           \
    static __inline__ type NXSwapLittle##Name##ToHost(type value) { return (kept)value; }
_SYSROOT_NX_INTEGER(Short, unsigned short, unsigned short)
_SYSROOT_NX_INTEGER(Int, unsigned int, unsigned int)
_SYSROOT_NX_INTEGER(Long, unsigned long, __uint32_t)
_SYSROOT_NX_INTEGER(LongLong, unsigned long long, unsigned long long)
#undef _SYSROOT_NX_INTEGER

#define _SYSROOT_NX_NUMBER(Name, type)                                                              \
    static __inline__ NXSwapped##Name NXSwapHost##Name##ToBig(type value) {                         \
        return NXSwap##Name(NXConvertHost##Name##ToSwapped(value));                                 \
    }                                                                                               \
    static __inline__ type NXSwapBig##Name##ToHost(NXSwapped##Name value) {                         \
        return NXConvertSwapped##Name##ToHost(NXSwap##Name(value));                                 \
    }                                                                                               \
    static __inline__ NXSwapped##Name NXSwapHost##Name##ToLittle(type value) {                      \
        return NXConvertHost##Name##ToSwapped(value);                                               \
    }                                                                                               \
    static __inline__ type NXSwapLittle##Name##ToHost(NXSwapped##Name value) {                      \
        return NXConvertSwapped##Name##ToHost(value);                                               \
    }
_SYSROOT_NX_NUMBER(Float, float)
_SYSROOT_NX_NUMBER(Double, double)
#undef _SYSROOT_NX_NUMBER

#endif
