/* A time on one of Mach's clocks, and how many of one unit are in another. */
#ifndef _SYSROOT_MACH_CLOCK_TYPES_H
#define _SYSROOT_MACH_CLOCK_TYPES_H

#include <mach/vm_types.h>

typedef int clock_res_t;

struct mach_timespec {
    unsigned int tv_sec;
    clock_res_t tv_nsec;
};
typedef struct mach_timespec mach_timespec_t;

#ifndef NSEC_PER_SEC
#define NSEC_PER_SEC 1000000000ull
#define NSEC_PER_MSEC 1000000ull
#define NSEC_PER_USEC 1000ull
#define USEC_PER_SEC 1000000ull
#endif

#endif
