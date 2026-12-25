/* Function-like macros of <netinet6/in6.h>: tests on IPv6 addresses, from
   RFC 3493 and RFC 4291. Each takes a pointer to struct in6_addr. */
#ifndef _SYSROOT_MACROS_NETINET6_IN6_H_
#define _SYSROOT_MACROS_NETINET6_IN6_H_

/* Byte n of the address as it goes on the wire. */
#define __SYSROOT_IN6_BYTE(a, n) ((a)->s6_addr[n])
/* Whether bytes 0 to 9, which the IPv4-embedding forms share, are zero. */
#define __SYSROOT_IN6_ZERO80(a) \
    ((a)->__u6_addr.__u6_addr32[0] == 0 && (a)->__u6_addr.__u6_addr32[1] == 0 && \
     (a)->__u6_addr.__u6_addr16[4] == 0)
/* The last 32 bits as an integer in host byte order. */
#define __SYSROOT_IN6_LOW32(a) __builtin_bswap32((a)->__u6_addr.__u6_addr32[3])

/* Whether two addresses are the same. */
#define IN6_ARE_ADDR_EQUAL(a, b) \
    (__builtin_memcmp(&(a)->s6_addr[0], &(b)->s6_addr[0], sizeof(struct in6_addr)) == 0)

/* An IPv4-compatible address, ::a.b.c.d. The unspecified and loopback
   addresses have the same prefix and are not of this kind. */
#define IN6_IS_ADDR_V4COMPAT(a) \
    (__SYSROOT_IN6_ZERO80(a) && (a)->__u6_addr.__u6_addr16[5] == 0 && __SYSROOT_IN6_LOW32(a) > 1)
/* The unspecified address, ::, and the loopback address, ::1. */
#define IN6_IS_ADDR_UNSPECIFIED(a) \
    (__SYSROOT_IN6_ZERO80(a) && (a)->__u6_addr.__u6_addr16[5] == 0 && __SYSROOT_IN6_LOW32(a) == 0)
#define IN6_IS_ADDR_LOOPBACK(a) \
    (__SYSROOT_IN6_ZERO80(a) && (a)->__u6_addr.__u6_addr16[5] == 0 && __SYSROOT_IN6_LOW32(a) == 1)
/* An IPv4-mapped address, ::ffff:a.b.c.d. */
#define IN6_IS_ADDR_V4MAPPED(a) \
    (__SYSROOT_IN6_ZERO80(a) && (a)->__u6_addr.__u6_addr16[5] == 0xffff)
/* A 6to4 address, 2002::/16 (RFC 3056). */
#define IN6_IS_ADDR_6TO4(x) \
    (__SYSROOT_IN6_BYTE(x, 0) == 0x20 && __SYSROOT_IN6_BYTE(x, 1) == 0x02)

/* Unicast scopes: link-local fe80::/10, site-local fec0::/10, and unique
   local fc00::/7 (RFC 4193). */
#define IN6_IS_ADDR_LINKLOCAL(a) \
    (__SYSROOT_IN6_BYTE(a, 0) == 0xfe && __SYSROOT_IN6_BYTE(a, 1) >> 6 == 2)
#define IN6_IS_ADDR_SITELOCAL(a) \
    (__SYSROOT_IN6_BYTE(a, 0) == 0xfe && __SYSROOT_IN6_BYTE(a, 1) >> 6 == 3)
#define IN6_IS_ADDR_UNIQUE_LOCAL(a) (__SYSROOT_IN6_BYTE(a, 0) >> 1 == 0x7e)

/* Multicast, ff00::/8. The second byte holds four flags, then the scope;
   the flags are left in place, as the IPV6_ADDR_MC_FLAGS_ constants are. */
#define IN6_IS_ADDR_MULTICAST(a) (__SYSROOT_IN6_BYTE(a, 0) == 0xff)
#define IPV6_ADDR_MC_FLAGS(a) (__SYSROOT_IN6_BYTE(a, 1) & 0xf0)
#define __IPV6_ADDR_MC_SCOPE(a) (__SYSROOT_IN6_BYTE(a, 1) & 0x0f)

/* A multicast address made from a unicast prefix, ff30::/12 (RFC 3306). */
#define IN6_IS_ADDR_UNICAST_BASED_MULTICAST(a) \
    (IN6_IS_ADDR_MULTICAST(a) && IPV6_ADDR_MC_FLAGS(a) == IPV6_ADDR_MC_FLAGS_UNICAST_BASED)

/* A multicast address of one scope. */
#define __SYSROOT_IN6_MC_IN(a, scope) (IN6_IS_ADDR_MULTICAST(a) && __IPV6_ADDR_MC_SCOPE(a) == (scope))
#define IN6_IS_ADDR_MC_NODELOCAL(a) __SYSROOT_IN6_MC_IN(a, __IPV6_ADDR_SCOPE_NODELOCAL)
#define IN6_IS_ADDR_MC_LINKLOCAL(a) __SYSROOT_IN6_MC_IN(a, __IPV6_ADDR_SCOPE_LINKLOCAL)
#define IN6_IS_ADDR_MC_SITELOCAL(a) __SYSROOT_IN6_MC_IN(a, __IPV6_ADDR_SCOPE_SITELOCAL)
#define IN6_IS_ADDR_MC_ORGLOCAL(a) __SYSROOT_IN6_MC_IN(a, __IPV6_ADDR_SCOPE_ORGLOCAL)
#define IN6_IS_ADDR_MC_GLOBAL(a) __SYSROOT_IN6_MC_IN(a, __IPV6_ADDR_SCOPE_GLOBAL)

#endif
