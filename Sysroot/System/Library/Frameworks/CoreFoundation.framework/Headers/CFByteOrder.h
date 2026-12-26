/* Byte order: which one the processor has, and integers and floating-point
 * numbers to and from the other. See "Byte-Order Utilities" in Apple's Core
 * Foundation documentation. */
#ifndef _SYSROOT_CF_BYTEORDER_H
#define _SYSROOT_CF_BYTEORDER_H

#include <CoreFoundation/CFBase.h>

/* Every processor these headers are for keeps the low byte first. */
#if !defined(__LITTLE_ENDIAN__)
#error "CFByteOrder.h is written for little-endian processors"
#endif

enum __CFByteOrder {
    CFByteOrderUnknown,
    CFByteOrderLittleEndian,
    CFByteOrderBigEndian
};
typedef CFIndex CFByteOrder;

CF_INLINE CFByteOrder CFByteOrderGetCurrent(void) { return CFByteOrderLittleEndian; }

/* Integers: reversed always, for big-endian data, and for little-endian
 * data, which is as the processor has it. */
CF_INLINE uint16_t CFSwapInt16(uint16_t value) { return __builtin_bswap16(value); }
CF_INLINE uint32_t CFSwapInt32(uint32_t value) { return __builtin_bswap32(value); }
CF_INLINE uint64_t CFSwapInt64(uint64_t value) { return __builtin_bswap64(value); }

CF_INLINE uint16_t CFSwapInt16BigToHost(uint16_t value) { return CFSwapInt16(value); }
CF_INLINE uint32_t CFSwapInt32BigToHost(uint32_t value) { return CFSwapInt32(value); }
CF_INLINE uint64_t CFSwapInt64BigToHost(uint64_t value) { return CFSwapInt64(value); }
CF_INLINE uint16_t CFSwapInt16HostToBig(uint16_t value) { return CFSwapInt16(value); }
CF_INLINE uint32_t CFSwapInt32HostToBig(uint32_t value) { return CFSwapInt32(value); }
CF_INLINE uint64_t CFSwapInt64HostToBig(uint64_t value) { return CFSwapInt64(value); }

CF_INLINE uint16_t CFSwapInt16LittleToHost(uint16_t value) { return value; }
CF_INLINE uint32_t CFSwapInt32LittleToHost(uint32_t value) { return value; }
CF_INLINE uint64_t CFSwapInt64LittleToHost(uint64_t value) { return value; }
CF_INLINE uint16_t CFSwapInt16HostToLittle(uint16_t value) { return value; }
CF_INLINE uint32_t CFSwapInt32HostToLittle(uint32_t value) { return value; }
CF_INLINE uint64_t CFSwapInt64HostToLittle(uint64_t value) { return value; }

/* Floating-point numbers, whose swapped form (big-endian) is kept as an
 * integer: as a number, loading it could change its bits. */
typedef struct {
    uint32_t v;
} CFSwappedFloat32;
typedef struct {
    uint64_t v;
} CFSwappedFloat64;

CF_INLINE CFSwappedFloat32 CFConvertFloat32HostToSwapped(Float32 number) {
    CFSwappedFloat32 swapped;
    __builtin_memcpy(&swapped.v, &number, sizeof number);
    swapped.v = CFSwapInt32(swapped.v);
    return swapped;
}

CF_INLINE Float32 CFConvertFloat32SwappedToHost(CFSwappedFloat32 swapped) {
    Float32 number;
    swapped.v = CFSwapInt32(swapped.v);
    __builtin_memcpy(&number, &swapped.v, sizeof number);
    return number;
}

CF_INLINE CFSwappedFloat64 CFConvertFloat64HostToSwapped(Float64 number) {
    CFSwappedFloat64 swapped;
    __builtin_memcpy(&swapped.v, &number, sizeof number);
    swapped.v = CFSwapInt64(swapped.v);
    return swapped;
}

CF_INLINE Float64 CFConvertFloat64SwappedToHost(CFSwappedFloat64 swapped) {
    Float64 number;
    swapped.v = CFSwapInt64(swapped.v);
    __builtin_memcpy(&number, &swapped.v, sizeof number);
    return number;
}

/* The same by the names of C's types. */
CF_INLINE CFSwappedFloat32 CFConvertFloatHostToSwapped(float number) {
    return CFConvertFloat32HostToSwapped(number);
}
CF_INLINE float CFConvertFloatSwappedToHost(CFSwappedFloat32 swapped) {
    return CFConvertFloat32SwappedToHost(swapped);
}
CF_INLINE CFSwappedFloat64 CFConvertDoubleHostToSwapped(double number) {
    return CFConvertFloat64HostToSwapped(number);
}
CF_INLINE double CFConvertDoubleSwappedToHost(CFSwappedFloat64 swapped) {
    return CFConvertFloat64SwappedToHost(swapped);
}

#endif
