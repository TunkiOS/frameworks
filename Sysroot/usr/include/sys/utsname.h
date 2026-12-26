/* The system's name and version. POSIX <sys/utsname.h>; see uname(3). */
#ifndef _SYSROOT_SYS_UTSNAME_H
#define _SYSROOT_SYS_UTSNAME_H

#include <sys/cdefs.h>

#define _SYS_NAMELEN 256

struct utsname {
    char sysname[_SYS_NAMELEN];
    char nodename[_SYS_NAMELEN];
    char release[_SYS_NAMELEN];
    char version[_SYS_NAMELEN];
    char machine[_SYS_NAMELEN];
};

__BEGIN_DECLS

int uname(struct utsname *);

__END_DECLS

#endif
