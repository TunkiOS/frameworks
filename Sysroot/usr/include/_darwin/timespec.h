/* struct timespec, for <time.h>, <sys/stat.h>, <sys/event.h> and the others
 * POSIX has declare it. See clock_gettime(3). */
#ifndef _SYSROOT_TIMESPEC_H
#define _SYSROOT_TIMESPEC_H

#include <_darwin/types.h>

struct timespec {
    __darwin_time_t tv_sec;
    long tv_nsec;
};

#endif
