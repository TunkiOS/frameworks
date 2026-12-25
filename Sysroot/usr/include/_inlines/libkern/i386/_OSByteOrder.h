/* Inline functions of <libkern/i386/_OSByteOrder.h>: byte reversal as
   functions. */
#ifndef _SYSROOT_INLINES_LIBKERN_I386__OSBYTEORDER_H_
#define _SYSROOT_INLINES_LIBKERN_I386__OSBYTEORDER_H_

/* The 2 bytes of _data in the opposite order. */
__DARWIN_OS_INLINE __uint16_t
_OSSwapInt16(__uint16_t _data)
{
    return __builtin_bswap16(_data);
}

/* The 4 bytes of _data in the opposite order. */
__DARWIN_OS_INLINE __uint32_t
_OSSwapInt32(__uint32_t _data)
{
    return __builtin_bswap32(_data);
}

/* The 8 bytes of _data in the opposite order. */
__DARWIN_OS_INLINE __uint64_t
_OSSwapInt64(__uint64_t _data)
{
    return __builtin_bswap64(_data);
}

#endif
