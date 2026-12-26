/* The computer's identifier. See gethostuuid(3). */
#ifndef _SYSROOT_GETHOSTUUID_H
#define _SYSROOT_GETHOSTUUID_H

#include <_darwin/timespec.h>

typedef __darwin_uuid_t uuid_t;

__BEGIN_DECLS

int gethostuuid(uuid_t, const struct timespec *);

__END_DECLS

#endif
