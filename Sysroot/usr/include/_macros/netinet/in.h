/* Function-like macros of <netinet/in.h>: tests on IPv4 addresses. All but
   IN_ARE_ADDR_EQUAL take an address as an integer in host byte order. */
#ifndef _SYSROOT_MACROS_NETINET_IN_H_
#define _SYSROOT_MACROS_NETINET_IN_H_

/* Whether the leading bits of address i, those set in mask, equal net. */
#define __SYSROOT_IN_NET(i, mask, net) (((u_int32_t)(i) & (u_int32_t)(mask)) == (u_int32_t)(net))

/* The historical classes, told apart by the first one to four bits. */
#define IN_CLASSA(i) __SYSROOT_IN_NET(i, 0x80000000, 0x00000000)
#define IN_CLASSB(i) __SYSROOT_IN_NET(i, 0xc0000000, 0x80000000)
#define IN_CLASSC(i) __SYSROOT_IN_NET(i, 0xe0000000, 0xc0000000)
#define IN_CLASSD(i) __SYSROOT_IN_NET(i, IN_CLASSD_NET, INADDR_UNSPEC_GROUP)

/* Class D is multicast, 224.0.0.0/4; above it is the reserved 240.0.0.0/4. */
#define IN_MULTICAST(i) IN_CLASSD(i)
#define IN_EXPERIMENTAL(i) __SYSROOT_IN_NET(i, 0xf0000000, 0xf0000000)
#define IN_BADCLASS(i) IN_EXPERIMENTAL(i)

/* Link-local, 169.254.0.0/16 (RFC 3927). */
#define IN_LINKLOCAL(i) __SYSROOT_IN_NET(i, IN_CLASSB_NET, IN_LINKLOCALNETNUM)

/* Loopback, 127.0.0.0/8, and "this network", 0.0.0.0/8 (RFC 1122). */
#define IN_LOOPBACK(i) __SYSROOT_IN_NET(i, IN_CLASSA_NET, 0x7f000000)
#define IN_ZERONET(i) __SYSROOT_IN_NET(i, IN_CLASSA_NET, 0x00000000)

/* Private networks: 10/8, 172.16/12 and 192.168/16 (RFC 1918). */
#define IN_PRIVATE(i) \
    (__SYSROOT_IN_NET(i, 0xff000000, 0x0a000000) || \
     __SYSROOT_IN_NET(i, 0xfff00000, 0xac100000) || \
     __SYSROOT_IN_NET(i, 0xffff0000, 0xc0a80000))

/* Multicast groups that stay on the local network, 224.0.0.0/24 (RFC 5771). */
#define IN_LOCAL_GROUP(i) __SYSROOT_IN_NET(i, IN_CLASSC_NET, INADDR_UNSPEC_GROUP)

/* An address of either link-only kind. */
#define IN_ANY_LOCAL(i) (IN_LINKLOCAL(i) || IN_LOCAL_GROUP(i))

/* Whether two struct in_addr, given by address, are the same. */
#define IN_ARE_ADDR_EQUAL(a, b) ((a)->s_addr == (b)->s_addr)

#endif
