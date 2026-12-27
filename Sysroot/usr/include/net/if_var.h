/* What the system reports of an interface: getifaddrs(3) gives it with the
 * interface's link address. */
#ifndef _SYSROOT_NET_IF_VAR_H
#define _SYSROOT_NET_IF_VAR_H

#include <_darwin/types.h>
#include <sys/types.h>

struct timeval32 {
    __int32_t tv_sec;
    __int32_t tv_usec;
};

#pragma pack(push, 4)
struct if_data {
    u_char ifi_type; /* an IFT_ number of <net/if_types.h> */
    u_char ifi_typelen;
    u_char ifi_physical;
    u_char ifi_addrlen;
    u_char ifi_hdrlen;
    u_char ifi_recvquota;
    u_char ifi_xmitquota;
    u_char ifi_unused1;
    u_int32_t ifi_mtu;
    u_int32_t ifi_metric;
    u_int32_t ifi_baudrate;
    /* Counts since the interface came up. */
    u_int32_t ifi_ipackets;
    u_int32_t ifi_ierrors;
    u_int32_t ifi_opackets;
    u_int32_t ifi_oerrors;
    u_int32_t ifi_collisions;
    u_int32_t ifi_ibytes;
    u_int32_t ifi_obytes;
    u_int32_t ifi_imcasts;
    u_int32_t ifi_omcasts;
    u_int32_t ifi_iqdrops;
    u_int32_t ifi_noproto;
    u_int32_t ifi_recvtiming;
    u_int32_t ifi_xmittiming;
    struct timeval32 ifi_lastchange;
    u_int32_t ifi_unused2;
    u_int32_t ifi_hwassist;
    u_int32_t ifi_reserved1;
    u_int32_t ifi_reserved2;
};
#pragma pack(pop)

#endif
