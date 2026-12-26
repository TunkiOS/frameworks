/*
 * Byte order: swapping integers, converting between this machine's order
 * and another, and reading and writing memory in a given order. See
 * byteorder(3). Every machine this serves is little-endian, so to and from
 * little-endian is no change, and to and from big-endian is a swap.
 */
#ifndef _SYSROOT_LIBKERN_OSBYTEORDER_H
#define _SYSROOT_LIBKERN_OSBYTEORDER_H

#include <_darwin/types.h>
#include <stdint.h>

/* This machine's order. */
enum {
    OSUnknownByteOrder,
    OSLittleEndian,
    OSBigEndian
};
static __inline__ int32_t OSHostByteOrder(void) {
    return OSLittleEndian;
}

/* Swapping, as functions and as expressions that are constant if their
 * argument is. */
static __inline__ __uint16_t _OSSwapInt16(__uint16_t value) {
    return __builtin_bswap16(value);
}
static __inline__ __uint32_t _OSSwapInt32(__uint32_t value) {
    return __builtin_bswap32(value);
}
static __inline__ __uint64_t _OSSwapInt64(__uint64_t value) {
    return __builtin_bswap64(value);
}
#define OSSwapInt16(value) ((__uint16_t)__builtin_bswap16((__uint16_t)(value)))
#define OSSwapInt32(value) ((__uint32_t)__builtin_bswap32((__uint32_t)(value)))
#define OSSwapInt64(value) ((__uint64_t)__builtin_bswap64((__uint64_t)(value)))
#define OSSwapConstInt16(value) OSSwapInt16(value)
#define OSSwapConstInt32(value) OSSwapInt32(value)
#define OSSwapConstInt64(value) OSSwapInt64(value)

/* Between this machine's order and big-endian. */
#define OSSwapHostToBigInt16(value) OSSwapInt16(value)
#define OSSwapHostToBigInt32(value) OSSwapInt32(value)
#define OSSwapHostToBigInt64(value) OSSwapInt64(value)
#define OSSwapHostToBigConstInt16(value) OSSwapInt16(value)
#define OSSwapHostToBigConstInt32(value) OSSwapInt32(value)
#define OSSwapHostToBigConstInt64(value) OSSwapInt64(value)
#define OSSwapBigToHostInt16(value) OSSwapInt16(value)
#define OSSwapBigToHostInt32(value) OSSwapInt32(value)
#define OSSwapBigToHostInt64(value) OSSwapInt64(value)
#define OSSwapBigToHostConstInt16(value) OSSwapInt16(value)
#define OSSwapBigToHostConstInt32(value) OSSwapInt32(value)
#define OSSwapBigToHostConstInt64(value) OSSwapInt64(value)

/* Between this machine's order and little-endian. */
#define OSSwapHostToLittleInt16(value) ((__uint16_t)(value))
#define OSSwapHostToLittleInt32(value) ((__uint32_t)(value))
#define OSSwapHostToLittleInt64(value) ((__uint64_t)(value))
#define OSSwapHostToLittleConstInt16(value) ((__uint16_t)(value))
#define OSSwapHostToLittleConstInt32(value) ((__uint32_t)(value))
#define OSSwapHostToLittleConstInt64(value) ((__uint64_t)(value))
#define OSSwapLittleToHostInt16(value) ((__uint16_t)(value))
#define OSSwapLittleToHostInt32(value) ((__uint32_t)(value))
#define OSSwapLittleToHostInt64(value) ((__uint64_t)(value))
#define OSSwapLittleToHostConstInt16(value) ((__uint16_t)(value))
#define OSSwapLittleToHostConstInt32(value) ((__uint32_t)(value))
#define OSSwapLittleToHostConstInt64(value) ((__uint64_t)(value))

/* Reading and writing at an offset in bytes from an address, which need not
 * be aligned: the pointer's type tells the compiler so. The first two of
 * each size keep the machine's order, the others swap it. */
#define _SYSROOT_OS_ACCESS(bits)                                                                               \
    static __inline__ uint##bits##_t _OSReadInt##bits(const volatile void *base, uintptr_t offset) {           \
        typedef const volatile uint##bits##_t anywhere __attribute__((__aligned__(1), __may_alias__));         \
        return *(anywhere *)((uintptr_t)base + offset);                                                        \
    }                                                                                                          \
    static __inline__ void _OSWriteInt##bits(volatile void *base, uintptr_t offset, uint##bits##_t value) {    \
        typedef volatile uint##bits##_t anywhere __attribute__((__aligned__(1), __may_alias__));               \
        *(anywhere *)((uintptr_t)base + offset) = value;                                                       \
    }                                                                                                          \
    static __inline__ uint##bits##_t OSReadSwapInt##bits(const volatile void *base, uintptr_t offset) {        \
        return OSSwapInt##bits(_OSReadInt##bits(base, offset));                                                \
    }                                                                                                          \
    static __inline__ void OSWriteSwapInt##bits(volatile void *base, uintptr_t offset, uint##bits##_t value) { \
        _OSWriteInt##bits(base, offset, OSSwapInt##bits(value));                                               \
    }
_SYSROOT_OS_ACCESS(16)
_SYSROOT_OS_ACCESS(32)
_SYSROOT_OS_ACCESS(64)
#undef _SYSROOT_OS_ACCESS

#define OSReadBigInt16(base, offset) OSReadSwapInt16(base, offset)
#define OSReadBigInt32(base, offset) OSReadSwapInt32(base, offset)
#define OSReadBigInt64(base, offset) OSReadSwapInt64(base, offset)
#define OSReadLittleInt16(base, offset) _OSReadInt16(base, offset)
#define OSReadLittleInt32(base, offset) _OSReadInt32(base, offset)
#define OSReadLittleInt64(base, offset) _OSReadInt64(base, offset)
#define OSWriteBigInt16(base, offset, value) OSWriteSwapInt16(base, offset, value)
#define OSWriteBigInt32(base, offset, value) OSWriteSwapInt32(base, offset, value)
#define OSWriteBigInt64(base, offset, value) OSWriteSwapInt64(base, offset, value)
#define OSWriteLittleInt16(base, offset, value) _OSWriteInt16(base, offset, value)
#define OSWriteLittleInt32(base, offset, value) _OSWriteInt32(base, offset, value)
#define OSWriteLittleInt64(base, offset, value) _OSWriteInt64(base, offset, value)

#endif
