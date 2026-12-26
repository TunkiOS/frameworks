/* The addresses of the network interfaces. See getifaddrs(3). */
#ifndef _SYSROOT_IFADDRS_H
#define _SYSROOT_IFADDRS_H

#include <sys/cdefs.h>

struct sockaddr;

struct ifaddrs {
    struct ifaddrs *ifa_next;
    char *ifa_name;
    unsigned int ifa_flags;
    struct sockaddr *ifa_addr;
    struct sockaddr *ifa_netmask;
    struct sockaddr *ifa_dstaddr;
    void *ifa_data;
};
#ifndef ifa_broadaddr
#define ifa_broadaddr ifa_dstaddr
#endif

__BEGIN_DECLS

int getifaddrs(struct ifaddrs **);
void freeifaddrs(struct ifaddrs *);

__END_DECLS

#endif
