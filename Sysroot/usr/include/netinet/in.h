/* Internet addresses and protocols, of versions 4 and 6. POSIX
 * <netinet/in.h>; see inet(4), ip(4), inet6(4) and ip6(4). */
#ifndef _SYSROOT_NETINET_IN_H
#define _SYSROOT_NETINET_IN_H

#include <machine/endian.h>
#include <stdint.h>
#include <sys/socket.h>

/* Protocols. */
#define IPPROTO_IP 0
#define IPPROTO_HOPOPTS 0
#define IPPROTO_ICMP 1
#define IPPROTO_IGMP 2
#define IPPROTO_IPV4 4
#define IPPROTO_IPIP IPPROTO_IPV4
#define IPPROTO_TCP 6
#define IPPROTO_UDP 17
#define IPPROTO_IPV6 41
#define IPPROTO_ROUTING 43
#define IPPROTO_FRAGMENT 44
#define IPPROTO_ESP 50
#define IPPROTO_AH 51
#define IPPROTO_ICMPV6 58
#define IPPROTO_NONE 59
#define IPPROTO_DSTOPTS 60
#define IPPROTO_RAW 255
#define IPPROTO_MAX 256

/* Ports below the first are reserved: whether anyone but the superuser may
 * bind one depends on the address. */
#define IPPORT_RESERVED 1024
#define IPPORT_USERRESERVED 5000

/* Version 4. */
struct in_addr {
    in_addr_t s_addr;
};
struct sockaddr_in {
    __uint8_t sin_len;
    sa_family_t sin_family;
    in_port_t sin_port;
    struct in_addr sin_addr;
    char sin_zero[8];
};
#define INET_ADDRSTRLEN 16

/* Addresses with a meaning, in the host's byte order. */
#define INADDR_ANY ((u_int32_t)0x00000000)
#define INADDR_BROADCAST ((u_int32_t)0xffffffff)
#define INADDR_LOOPBACK ((u_int32_t)0x7f000001)
#define INADDR_NONE 0xffffffff
#define INADDR_UNSPEC_GROUP ((u_int32_t)0xe0000000)
#define INADDR_ALLHOSTS_GROUP ((u_int32_t)0xe0000001)
#define INADDR_ALLRTRS_GROUP ((u_int32_t)0xe0000002)
#define INADDR_MAX_LOCAL_GROUP ((u_int32_t)0xe00000ff)
#define IN_LOOPBACKNET 127

/* The classes that addresses once had, in the host's byte order. */
#define IN_CLASSA(address) (((u_int32_t)(address) & 0x80000000) == 0)
#define IN_CLASSB(address) (((u_int32_t)(address) & 0xc0000000) == 0x80000000)
#define IN_CLASSC(address) (((u_int32_t)(address) & 0xe0000000) == 0xc0000000)
#define IN_CLASSD(address) (((u_int32_t)(address) & 0xf0000000) == 0xe0000000)
#define IN_MULTICAST(address) IN_CLASSD(address)

/* Options at the level of IPPROTO_IP. */
#define IP_OPTIONS 1
#define IP_HDRINCL 2
#define IP_TOS 3
#define IP_TTL 4
#define IP_RECVOPTS 5
#define IP_RECVRETOPTS 6
#define IP_RECVDSTADDR 7
#define IP_RETOPTS 8
#define IP_MULTICAST_IF 9
#define IP_MULTICAST_TTL 10
#define IP_MULTICAST_LOOP 11
#define IP_ADD_MEMBERSHIP 12
#define IP_DROP_MEMBERSHIP 13
#define IP_PORTRANGE 19
#define IP_RECVIF 20
#define IP_RECVTTL 24
#define IP_BOUND_IF 25
#define IP_PKTINFO 26
#define IP_RECVPKTINFO IP_PKTINFO
#define IP_RECVTOS 27
#define IP_DONTFRAG 28

struct ip_mreq {
    struct in_addr imr_multiaddr;
    struct in_addr imr_interface;
};
struct ip_mreqn {
    struct in_addr imr_multiaddr;
    struct in_addr imr_address;
    int imr_ifindex;
};
struct in_pktinfo {
    unsigned int ipi_ifindex;
    struct in_addr ipi_spec_dst;
    struct in_addr ipi_addr;
};

/* Version 6. */
typedef struct in6_addr {
    union {
        __uint8_t __u6_addr8[16];
        __uint16_t __u6_addr16[8];
        __uint32_t __u6_addr32[4];
    } __u6_addr;
} in6_addr_t;
#define s6_addr __u6_addr.__u6_addr8
struct sockaddr_in6 {
    __uint8_t sin6_len;
    sa_family_t sin6_family;
    in_port_t sin6_port;
    __uint32_t sin6_flowinfo;
    struct in6_addr sin6_addr;
    __uint32_t sin6_scope_id;
};
#define INET6_ADDRSTRLEN 46
#define SIN6_LEN

#define IN6ADDR_ANY_INIT { { { 0 } } }
#define IN6ADDR_LOOPBACK_INIT { { { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1 } } }

/* Tests of an address, by its first bytes. Each takes a const pointer to a
 * struct in6_addr. */
#define _SYSROOT_IN6_WORD(address, index) ((address)->__u6_addr.__u6_addr32[index])
#define IN6_ARE_ADDR_EQUAL(left, right) (__builtin_memcmp((left), (right), sizeof(struct in6_addr)) == 0)
#define IN6_IS_ADDR_UNSPECIFIED(address) \
    ((_SYSROOT_IN6_WORD(address, 0) | _SYSROOT_IN6_WORD(address, 1) \
      | _SYSROOT_IN6_WORD(address, 2) | _SYSROOT_IN6_WORD(address, 3)) == 0)
#define IN6_IS_ADDR_LOOPBACK(address) \
    ((_SYSROOT_IN6_WORD(address, 0) | _SYSROOT_IN6_WORD(address, 1) | _SYSROOT_IN6_WORD(address, 2)) == 0 \
     && _SYSROOT_IN6_WORD(address, 3) == htonl(1))
#define IN6_IS_ADDR_V4MAPPED(address) \
    ((_SYSROOT_IN6_WORD(address, 0) | _SYSROOT_IN6_WORD(address, 1)) == 0 \
     && _SYSROOT_IN6_WORD(address, 2) == htonl(0xffff))
#define IN6_IS_ADDR_V4COMPAT(address) \
    ((_SYSROOT_IN6_WORD(address, 0) | _SYSROOT_IN6_WORD(address, 1) | _SYSROOT_IN6_WORD(address, 2)) == 0 \
     && ntohl(_SYSROOT_IN6_WORD(address, 3)) > 1)
#define IN6_IS_ADDR_LINKLOCAL(address) ((address)->s6_addr[0] == 0xfe && ((address)->s6_addr[1] & 0xc0) == 0x80)
#define IN6_IS_ADDR_SITELOCAL(address) ((address)->s6_addr[0] == 0xfe && ((address)->s6_addr[1] & 0xc0) == 0xc0)
#define IN6_IS_ADDR_UNIQUE_LOCAL(address) (((address)->s6_addr[0] & 0xfe) == 0xfc)
#define IN6_IS_ADDR_MULTICAST(address) ((address)->s6_addr[0] == 0xff)
/* A multicast address says how far it reaches in the second byte's low half. */
#define _SYSROOT_IN6_REACHES(address, scope) (IN6_IS_ADDR_MULTICAST(address) && ((address)->s6_addr[1] & 0xf) == (scope))
#define IN6_IS_ADDR_MC_NODELOCAL(address) _SYSROOT_IN6_REACHES(address, 0x1)
#define IN6_IS_ADDR_MC_LINKLOCAL(address) _SYSROOT_IN6_REACHES(address, 0x2)
#define IN6_IS_ADDR_MC_SITELOCAL(address) _SYSROOT_IN6_REACHES(address, 0x5)
#define IN6_IS_ADDR_MC_ORGLOCAL(address) _SYSROOT_IN6_REACHES(address, 0x8)
#define IN6_IS_ADDR_MC_GLOBAL(address) _SYSROOT_IN6_REACHES(address, 0xe)

/* Options at the level of IPPROTO_IPV6. */
#define IPV6_UNICAST_HOPS 4
#define IPV6_MULTICAST_IF 9
#define IPV6_MULTICAST_HOPS 10
#define IPV6_MULTICAST_LOOP 11
#define IPV6_JOIN_GROUP 12
#define IPV6_LEAVE_GROUP 13
#define IPV6_V6ONLY 27
#define IPV6_RECVTCLASS 35
#define IPV6_TCLASS 36
#define IPV6_BOUND_IF 125

/* Groups of either family, at the level of the family (RFC 3678). */
#define MCAST_JOIN_GROUP 80
#define MCAST_LEAVE_GROUP 81
#define MCAST_JOIN_SOURCE_GROUP 82
#define MCAST_LEAVE_SOURCE_GROUP 83

#pragma pack(push, 4)
struct group_req {
    uint32_t gr_interface;
    struct sockaddr_storage gr_group;
};
struct group_source_req {
    uint32_t gsr_interface;
    struct sockaddr_storage gsr_group;
    struct sockaddr_storage gsr_source;
};
#pragma pack(pop)

struct ipv6_mreq {
    struct in6_addr ipv6mr_multiaddr;
    unsigned int ipv6mr_interface;
};

__BEGIN_DECLS

extern const struct in6_addr in6addr_any;
extern const struct in6_addr in6addr_loopback;

int bindresvport(int, struct sockaddr_in *);

__END_DECLS

#endif
