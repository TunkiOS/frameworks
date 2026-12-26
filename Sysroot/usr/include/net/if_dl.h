/* The address of an interface itself, in the family AF_LINK. See
 * link_ntoa(3). */
#ifndef _SYSROOT_NET_IF_DL_H
#define _SYSROOT_NET_IF_DL_H

#include <sys/types.h>

/* sdl_data holds the interface's name and then its address; it may be
 * longer than it is declared. */
struct sockaddr_dl {
    u_char sdl_len;
    u_char sdl_family;
    u_short sdl_index;
    u_char sdl_type;
    u_char sdl_nlen;
    u_char sdl_alen;
    u_char sdl_slen;
    char sdl_data[12];
};
#define LLADDR(address) ((caddr_t)((address)->sdl_data + (address)->sdl_nlen))

__BEGIN_DECLS

void link_addr(const char *, struct sockaddr_dl *);
char *link_ntoa(const struct sockaddr_dl *);

__END_DECLS

#endif
