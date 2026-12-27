/* Network interfaces. POSIX <net/if.h>; see if_nametoindex(3) and
 * netintro(4). */
#ifndef _SYSROOT_NET_IF_H
#define _SYSROOT_NET_IF_H

#include <net/if_var.h>
#include <sys/socket.h>
#include <sys/types.h>

#define IF_NAMESIZE 16
#define IFNAMSIZ IF_NAMESIZE

/* What an interface is and is doing. */
#define IFF_UP 0x1
#define IFF_BROADCAST 0x2
#define IFF_DEBUG 0x4
#define IFF_LOOPBACK 0x8
#define IFF_POINTOPOINT 0x10
#define IFF_NOTRAILERS 0x20
#define IFF_RUNNING 0x40
#define IFF_NOARP 0x80
#define IFF_PROMISC 0x100
#define IFF_ALLMULTI 0x200
#define IFF_OACTIVE 0x400
#define IFF_SIMPLEX 0x800
#define IFF_LINK0 0x1000
#define IFF_LINK1 0x2000
#define IFF_LINK2 0x4000
#define IFF_MULTICAST 0x8000

struct if_nameindex {
    unsigned int if_index;
    char *if_name;
};

/* What the requests of <sys/sockio.h> take: an interface, and what is asked
 * or told of it; or room for a list of all of them. The two with
 * a pointer are packed to four bytes, the same in every program. */
struct ifdevmtu {
    int ifdm_current;
    int ifdm_min;
    int ifdm_max;
};
#pragma pack(push, 4)
struct ifkpi {
    unsigned int ifk_module_id;
    unsigned int ifk_type;
    union {
        void *ifk_ptr;
        int ifk_value;
    } ifk_data;
};
#pragma pack(pop)
struct ifreq {
    char ifr_name[IFNAMSIZ];
    union {
        struct sockaddr ifru_addr;
        struct sockaddr ifru_dstaddr;
        struct sockaddr ifru_broadaddr;
        short ifru_flags;
        int ifru_metric;
        int ifru_mtu;
        int ifru_phys;
        int ifru_media;
        int ifru_intval;
        caddr_t ifru_data;
        struct ifdevmtu ifru_devmtu;
        struct ifkpi ifru_kpi;
        u_int32_t ifru_wake_flags;
        u_int32_t ifru_route_refcnt;
        int ifru_cap[2];
        u_int32_t ifru_functional_type;
        u_int32_t ifru_peer_egress_functional_type;
        u_int8_t ifru_is_directlink;
        u_int8_t ifru_is_vpn;
        u_int8_t ifru_is_companionlink;
    } ifr_ifru;
};
#define ifr_addr ifr_ifru.ifru_addr
#define ifr_dstaddr ifr_ifru.ifru_dstaddr
#define ifr_broadaddr ifr_ifru.ifru_broadaddr
#define ifr_flags ifr_ifru.ifru_flags
#define ifr_metric ifr_ifru.ifru_metric
#define ifr_mtu ifr_ifru.ifru_mtu
#define ifr_media ifr_ifru.ifru_media
#define ifr_data ifr_ifru.ifru_data

#pragma pack(push, 4)
struct ifconf {
    int ifc_len;
    union {
        caddr_t ifcu_buf;
        struct ifreq *ifcu_req;
    } ifc_ifcu;
};
#pragma pack(pop)
#define ifc_buf ifc_ifcu.ifcu_buf
#define ifc_req ifc_ifcu.ifcu_req

__BEGIN_DECLS

unsigned int if_nametoindex(const char *);
char *if_indextoname(unsigned int, char *);
struct if_nameindex *if_nameindex(void);
void if_freenameindex(struct if_nameindex *);

__END_DECLS

#endif
