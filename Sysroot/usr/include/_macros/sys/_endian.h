/* Function-like macros of <sys/_endian.h>: host and network byte order
 * (man 3 byteorder). Both Darwin architectures are little-endian. */
#ifndef _SYSROOT_MACROS_SYS__ENDIAN_H_
#define _SYSROOT_MACROS_SYS__ENDIAN_H_

/* Network order is big-endian, so both directions are the same byte swap. */
#define ntohs(x) __DARWIN_OSSwapInt16(x)
#define htons(x) __DARWIN_OSSwapInt16(x)
#define ntohl(x) __DARWIN_OSSwapInt32(x)
#define htonl(x) __DARWIN_OSSwapInt32(x)
#define ntohll(x) __DARWIN_OSSwapInt64(x)
#define htonll(x) __DARWIN_OSSwapInt64(x)

/* The same conversions, done in place on a variable. */
#define NTOHS(x) ((x) = ntohs((__uint16_t)(x)))
#define NTOHL(x) ((x) = ntohl((__uint32_t)(x)))
#define NTOHLL(x) ((x) = ntohll((__uint64_t)(x)))
#define HTONS(x) ((x) = htons((__uint16_t)(x)))
#define HTONL(x) ((x) = htonl((__uint32_t)(x)))
#define HTONLL(x) ((x) = htonll((__uint64_t)(x)))

#endif
