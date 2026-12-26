/* The clock that counts from when the machine started, in units of its own;
 * mach_timebase_info() gives the fraction that makes them nanoseconds. See
 * also CLOCK_UPTIME_RAW in clock_gettime(3). */
#ifndef _SYSROOT_MACH_MACH_TIME_H
#define _SYSROOT_MACH_MACH_TIME_H

#include <mach/kern_return.h>
#include <stdint.h>
#include <sys/cdefs.h>

struct mach_timebase_info {
    uint32_t numer;
    uint32_t denom;
};
typedef struct mach_timebase_info mach_timebase_info_data_t;
typedef struct mach_timebase_info *mach_timebase_info_t;

__BEGIN_DECLS

extern kern_return_t mach_timebase_info(mach_timebase_info_t fraction);

/* The time now: not counting while the machine sleeps, and counting. The
 * approximate ones are quicker and may be a little late. */
extern uint64_t mach_absolute_time(void);
extern uint64_t mach_approximate_time(void);
extern uint64_t mach_continuous_time(void);
extern uint64_t mach_continuous_approximate_time(void);

/* Blocks until mach_absolute_time() reaches `deadline`. */
extern kern_return_t mach_wait_until(uint64_t deadline);

__END_DECLS

#endif
