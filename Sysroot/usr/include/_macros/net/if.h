/* Function-like macro of <net/if.h>, for walking the list SIOCGIFCONF
   returns. */
#ifndef _SYSROOT_MACROS_NET_IF_H_
#define _SYSROOT_MACROS_NET_IF_H_

/* The bytes one entry of the list takes: its name and its address, which may
   be longer than a struct sockaddr but is never given less room than one. */
#define _SIZEOF_ADDR_IFREQ(ifr) \
    (IFNAMSIZ + ((ifr).ifr_addr.sa_len > sizeof(struct sockaddr) ? \
                 (ifr).ifr_addr.sa_len : sizeof(struct sockaddr)))

#endif
