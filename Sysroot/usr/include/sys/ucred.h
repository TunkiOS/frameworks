/* Who a process, or the other end of a socket, acts for. See unix(4),
 * LOCAL_PEERCRED. */
#ifndef _SYSROOT_SYS_UCRED_H
#define _SYSROOT_SYS_UCRED_H

#include <sys/param.h>
#include <sys/types.h>

struct ucred;

struct xucred {
    u_int cr_version;
    uid_t cr_uid;
    short cr_ngroups;
    gid_t cr_groups[NGROUPS];
};
#define XUCRED_VERSION 0

#endif
