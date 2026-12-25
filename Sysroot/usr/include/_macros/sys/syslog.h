/* The parts of a log priority, for <syslog.h> (man 3 syslog). */
#ifndef _SYSROOT_MACROS_SYS_SYSLOG_H_
#define _SYSROOT_MACROS_SYS_SYSLOG_H_

/* A priority is a level in the low three bits and a facility above them. */
#define LOG_PRI(p) ((p) & LOG_PRIMASK)
#define LOG_FAC(p) (((p) & LOG_FACMASK) >> 3)
#define LOG_MAKEPRI(fac, pri) ((fac) | (pri))

/* Masks for setlogmask: one level, and every level up to one. */
#define LOG_MASK(pri) (1 << (pri))
#define LOG_UPTO(pri) ((1 << ((pri) + 1)) - 1)

#endif
