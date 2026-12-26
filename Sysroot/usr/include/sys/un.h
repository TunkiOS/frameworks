/* The addresses of sockets in the file system. POSIX <sys/un.h>; see
 * unix(4). */
#ifndef _SYSROOT_SYS_UN_H
#define _SYSROOT_SYS_UN_H

#include <_darwin/types.h>

typedef __uint8_t sa_family_t;

struct sockaddr_un {
    unsigned char sun_len;
    sa_family_t sun_family;
    char sun_path[104];
};

/* Socket options at this level: who is at the other end. */
#define SOL_LOCAL 0
#define LOCAL_PEERCRED 0x001
#define LOCAL_PEERPID 0x002
#define LOCAL_PEEREPID 0x003
#define LOCAL_PEERUUID 0x004
#define LOCAL_PEEREUUID 0x005
#define LOCAL_PEERTOKEN 0x006

#endif
