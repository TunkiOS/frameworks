/* Inline functions of <libkern/OSByteOrder.h>: the host's byte order, and
   loads and stores in that order. */
#ifndef _SYSROOT_INLINES_LIBKERN_OSBYTEORDER_H_
#define _SYSROOT_INLINES_LIBKERN_OSBYTEORDER_H_

/* OSLittleEndian or OSBigEndian, whichever this machine is. */
__DARWIN_OS_INLINE int32_t
OSHostByteOrder(void)
{
#if __BYTE_ORDER__ == __ORDER_LITTLE_ENDIAN__
    return OSLittleEndian;
#elif __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
    return OSBigEndian;
#else
    return OSUnknownByteOrder;
#endif
}

/* The address is a byte offset from a base and need not be aligned. */

/* Load 16 bits as they are. */
__DARWIN_OS_INLINE uint16_t
_OSReadInt16(const volatile void *base, uintptr_t byteOffset)
{
    typedef uint16_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    return *(const volatile unaligned *)((uintptr_t)base + byteOffset);
}

/* Store 16 bits as they are. */
__DARWIN_OS_INLINE void
_OSWriteInt16(volatile void *base, uintptr_t byteOffset, uint16_t data)
{
    typedef uint16_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    *(volatile unaligned *)((uintptr_t)base + byteOffset) = data;
}

/* Load 32 bits as they are. */
__DARWIN_OS_INLINE uint32_t
_OSReadInt32(const volatile void *base, uintptr_t byteOffset)
{
    typedef uint32_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    return *(const volatile unaligned *)((uintptr_t)base + byteOffset);
}

/* Store 32 bits as they are. */
__DARWIN_OS_INLINE void
_OSWriteInt32(volatile void *base, uintptr_t byteOffset, uint32_t data)
{
    typedef uint32_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    *(volatile unaligned *)((uintptr_t)base + byteOffset) = data;
}

/* Load 64 bits as they are. */
__DARWIN_OS_INLINE uint64_t
_OSReadInt64(const volatile void *base, uintptr_t byteOffset)
{
    typedef uint64_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    return *(const volatile unaligned *)((uintptr_t)base + byteOffset);
}

/* Store 64 bits as they are. */
__DARWIN_OS_INLINE void
_OSWriteInt64(volatile void *base, uintptr_t byteOffset, uint64_t data)
{
    typedef uint64_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    *(volatile unaligned *)((uintptr_t)base + byteOffset) = data;
}

#endif
