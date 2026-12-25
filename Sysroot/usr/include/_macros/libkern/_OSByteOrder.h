/* Function-like macros of <libkern/_OSByteOrder.h>: byte reversal of 16, 32
   and 64-bit integers, for the C library's own headers. */
#ifndef _SYSROOT_MACROS_LIBKERN__OSBYTEORDER_H_
#define _SYSROOT_MACROS_LIBKERN__OSBYTEORDER_H_

/* The compiler folds its byte-swap builtins, so one form serves constants and
   run-time values alike. */
#define __DARWIN_OSSwapConstInt16(x) ((__uint16_t)__builtin_bswap16((__uint16_t)(x)))
#define __DARWIN_OSSwapConstInt32(x) ((__uint32_t)__builtin_bswap32((__uint32_t)(x)))
#define __DARWIN_OSSwapConstInt64(x) ((__uint64_t)__builtin_bswap64((__uint64_t)(x)))

/* The same for any value; the argument is evaluated once. */
#define __DARWIN_OSSwapInt16(x) ((__uint16_t)__builtin_bswap16((__uint16_t)(x)))
#define __DARWIN_OSSwapInt32(x) ((__uint32_t)__builtin_bswap32((__uint32_t)(x)))
#define __DARWIN_OSSwapInt64(x) ((__uint64_t)__builtin_bswap64((__uint64_t)(x)))

#endif
