/* struct timeval, for <sys/time.h>, <sys/select.h> and <sys/resource.h>. See
 * gettimeofday(2). */
#ifndef _SYSROOT_TIMEVAL_H
#define _SYSROOT_TIMEVAL_H

#include <_darwin/types.h>

struct timeval {
    __darwin_time_t tv_sec;
    __darwin_suseconds_t tv_usec;
};

#endif
