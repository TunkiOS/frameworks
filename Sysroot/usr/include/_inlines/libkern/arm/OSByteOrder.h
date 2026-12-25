/* Inline functions of <libkern/arm/OSByteOrder.h>: loads and stores of
   integers held in memory in the opposite byte order. */
#ifndef _SYSROOT_INLINES_LIBKERN_ARM_OSBYTEORDER_H_
#define _SYSROOT_INLINES_LIBKERN_ARM_OSBYTEORDER_H_

/* The address is a byte offset from a base and need not be aligned. */

/* Load 16 bits and reverse their bytes. */
OS_INLINE uint16_t
OSReadSwapInt16(const volatile void *_base, uintptr_t _offset)
{
    return _OSSwapInt16(((const volatile struct _OSUnalignedU16 *)((uintptr_t)_base + _offset))->__val);
}

/* Reverse the bytes of 16 bits and store them. */
OS_INLINE void
OSWriteSwapInt16(volatile void *_base, uintptr_t _offset, uint16_t _data)
{
    ((volatile struct _OSUnalignedU16 *)((uintptr_t)_base + _offset))->__val = _OSSwapInt16(_data);
}

/* Load 32 bits and reverse their bytes. */
OS_INLINE uint32_t
OSReadSwapInt32(const volatile void *_base, uintptr_t _offset)
{
    return _OSSwapInt32(((const volatile struct _OSUnalignedU32 *)((uintptr_t)_base + _offset))->__val);
}

/* Reverse the bytes of 32 bits and store them. */
OS_INLINE void
OSWriteSwapInt32(volatile void *_base, uintptr_t _offset, uint32_t _data)
{
    ((volatile struct _OSUnalignedU32 *)((uintptr_t)_base + _offset))->__val = _OSSwapInt32(_data);
}

/* Load 64 bits and reverse their bytes. */
OS_INLINE uint64_t
OSReadSwapInt64(const volatile void *_base, uintptr_t _offset)
{
    return _OSSwapInt64(((const volatile struct _OSUnalignedU64 *)((uintptr_t)_base + _offset))->__val);
}

/* Reverse the bytes of 64 bits and store them. */
OS_INLINE void
OSWriteSwapInt64(volatile void *_base, uintptr_t _offset, uint64_t _data)
{
    ((volatile struct _OSUnalignedU64 *)((uintptr_t)_base + _offset))->__val = _OSSwapInt64(_data);
}

#endif
