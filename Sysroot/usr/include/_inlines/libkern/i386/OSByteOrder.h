/* Inline functions of <libkern/i386/OSByteOrder.h>: loads and stores of
   integers held in memory in the opposite byte order. */
#ifndef _SYSROOT_INLINES_LIBKERN_I386_OSBYTEORDER_H_
#define _SYSROOT_INLINES_LIBKERN_I386_OSBYTEORDER_H_

/* The address is a byte offset from a base and need not be aligned. */

/* Load 16 bits and reverse their bytes. */
OS_INLINE uint16_t
OSReadSwapInt16(const volatile void *base, uintptr_t byteOffset)
{
    typedef uint16_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    return _OSSwapInt16(*(const volatile unaligned *)((uintptr_t)base + byteOffset));
}

/* Reverse the bytes of 16 bits and store them. */
OS_INLINE void
OSWriteSwapInt16(volatile void *base, uintptr_t byteOffset, uint16_t data)
{
    typedef uint16_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    *(volatile unaligned *)((uintptr_t)base + byteOffset) = _OSSwapInt16(data);
}

/* Load 32 bits and reverse their bytes. */
OS_INLINE uint32_t
OSReadSwapInt32(const volatile void *base, uintptr_t byteOffset)
{
    typedef uint32_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    return _OSSwapInt32(*(const volatile unaligned *)((uintptr_t)base + byteOffset));
}

/* Reverse the bytes of 32 bits and store them. */
OS_INLINE void
OSWriteSwapInt32(volatile void *base, uintptr_t byteOffset, uint32_t data)
{
    typedef uint32_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    *(volatile unaligned *)((uintptr_t)base + byteOffset) = _OSSwapInt32(data);
}

/* Load 64 bits and reverse their bytes. */
OS_INLINE uint64_t
OSReadSwapInt64(const volatile void *base, uintptr_t byteOffset)
{
    typedef uint64_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    return _OSSwapInt64(*(const volatile unaligned *)((uintptr_t)base + byteOffset));
}

/* Reverse the bytes of 64 bits and store them. */
OS_INLINE void
OSWriteSwapInt64(volatile void *base, uintptr_t byteOffset, uint64_t data)
{
    typedef uint64_t __attribute__((__aligned__(1), __may_alias__)) unaligned;
    *(volatile unaligned *)((uintptr_t)base + byteOffset) = _OSSwapInt64(data);
}

#endif
