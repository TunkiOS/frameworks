/* The older way to set a file's times. POSIX <utime.h>; see utime(3). */
#ifndef _SYSROOT_UTIME_H
#define _SYSROOT_UTIME_H

#include <_darwin/types.h>

typedef __darwin_time_t time_t;

struct utimbuf {
    time_t actime;
    time_t modtime;
};

__BEGIN_DECLS

int utime(const char *, const struct utimbuf *);

__END_DECLS

#endif
