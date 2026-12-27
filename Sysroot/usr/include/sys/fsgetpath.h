/* A file's path from its volume and its number there. See fsgetpath(2). */
#ifndef _SYSROOT_SYS_FSGETPATH_H
#define _SYSROOT_SYS_FSGETPATH_H

#include <Availability.h>
#include <sys/types.h>
#include <sys/mount.h>

__BEGIN_DECLS

ssize_t fsgetpath(char *, size_t, fsid_t *, uint64_t)
    __API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));

__END_DECLS

#endif
