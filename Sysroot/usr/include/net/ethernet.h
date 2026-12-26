/* Ethernet: the addresses, the header of a frame and its limits (IEEE 802.3),
 * and the kinds of packet (IANA's EtherTypes). See ethers(3). */
#ifndef _SYSROOT_NET_ETHERNET_H
#define _SYSROOT_NET_ETHERNET_H

#include <sys/cdefs.h>
#include <sys/types.h>

/* Lengths in bytes: an address, the type, the header and the checksum; and
 * the shortest and the longest frame with both. */
#define ETHER_ADDR_LEN 6
#define ETHER_TYPE_LEN 2
#define ETHER_CRC_LEN 4
#define ETHER_HDR_LEN 14
#define ETHER_MIN_LEN 64
#define ETHER_MAX_LEN 1518
#define ETHER_IS_VALID_LEN(length) ((length) >= ETHER_MIN_LEN && (length) <= ETHER_MAX_LEN)

/* The most and the least that a frame carries. */
#define ETHERMTU 1500
#define ETHERMIN 46

/* What to skip before a frame for what is after its header to be aligned. */
#define ETHER_ALIGN 2

typedef struct ether_addr {
    u_char octet[ETHER_ADDR_LEN];
} ether_addr_t;
#define ether_addr_octet octet

/* The start of a frame; the type is in network byte order. */
typedef struct ether_header {
    u_char ether_dhost[ETHER_ADDR_LEN];
    u_char ether_shost[ETHER_ADDR_LEN];
    u_short ether_type;
} ether_header_t;

/* Types. */
#define ETHERTYPE_PUP 0x0200
#define ETHERTYPE_IP 0x0800
#define ETHERTYPE_ARP 0x0806
#define ETHERTYPE_REVARP 0x8035
#define ETHERTYPE_VLAN 0x8100
#define ETHERTYPE_IPV6 0x86dd
#define ETHERTYPE_PAE 0x888e
#define ETHERTYPE_RSN_PREAUTH 0x88c7
#define ETHERTYPE_PTP 0x88f7
#define ETHERTYPE_LOOPBACK 0x9000

/* Types from TRAIL, NTRAILER of them, once had the header after the data. */
#define ETHERTYPE_TRAIL 0x1000
#define ETHERTYPE_NTRAILER 16

__BEGIN_DECLS

/* Between an address, its text and, in ethers(5), a host's name. */
struct ether_addr *ether_aton(const char *);
char *ether_ntoa(const struct ether_addr *);
int ether_hostton(const char *, struct ether_addr *);
int ether_ntohost(char *, const struct ether_addr *);
int ether_line(const char *, struct ether_addr *, char *);

__END_DECLS

#endif
