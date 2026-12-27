/* The header of a UDP datagram (RFC 768), its fields in network order, and
 * the options of a UDP socket. See udp(4). */
#ifndef _SYSROOT_NETINET_UDP_H
#define _SYSROOT_NETINET_UDP_H

#include <sys/types.h>

struct udphdr {
    u_short uh_sport;
    u_short uh_dport;
    u_short uh_ulen;
    u_short uh_sum;
};

#define UDP_NOCKSUM 0x01

#endif
