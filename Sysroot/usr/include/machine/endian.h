/* Byte order: which one this machine has, and conversions to and from the
 * network's, which is big-endian. <arpa/inet.h> and <netinet/in.h> include
 * this. See byteorder(3). */
#ifndef _SYSROOT_MACHINE_ENDIAN_H
#define _SYSROOT_MACHINE_ENDIAN_H

#include <_darwin/types.h>

/* Digit 1 stands for a word's least significant byte and 4 for its most
 * significant one, in the order they have in memory. */
#define LITTLE_ENDIAN 1234
#define BIG_ENDIAN 4321
#define PDP_ENDIAN 3412
#if __BYTE_ORDER__ != __ORDER_LITTLE_ENDIAN__
#error "Darwin's 64-bit machines are little-endian."
#endif
#define BYTE_ORDER LITTLE_ENDIAN

/* Swapping is its own inverse, so both directions are the same operation. */
#define htons(value) ((__uint16_t)__builtin_bswap16((__uint16_t)(value)))
#define htonl(value) ((__uint32_t)__builtin_bswap32((__uint32_t)(value)))
#define htonll(value) ((__uint64_t)__builtin_bswap64((__uint64_t)(value)))
#define ntohs(value) htons(value)
#define ntohl(value) htonl(value)
#define ntohll(value) htonll(value)

#endif
