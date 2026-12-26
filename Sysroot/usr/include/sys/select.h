/* Waiting on several descriptors. POSIX <sys/select.h>; see select(2). */
#ifndef _SYSROOT_SYS_SELECT_H
#define _SYSROOT_SYS_SELECT_H

#include <_darwin/fdset.h>
#include <_darwin/timespec.h>
#include <_darwin/timeval.h>

typedef __darwin_time_t time_t;
typedef __darwin_suseconds_t suseconds_t;
typedef __darwin_sigset_t sigset_t;

/* A set may be longer than an fd_set if the program says so, by one of two
 * names, or has asked for macOS's own additions. Those are other functions,
 * which do not refuse a count past FD_SETSIZE. */
#if defined(_DARWIN_UNLIMITED_SELECT) || defined(_DARWIN_C_SOURCE)
#define _SYSROOT_SELECT(name) __asm("_" #name "$DARWIN_EXTSN")
#else
#define _SYSROOT_SELECT(name) _SYSROOT_1050(name)
#endif

__BEGIN_DECLS

int select(int, fd_set *_SYSROOT_RESTRICT, fd_set *_SYSROOT_RESTRICT, fd_set *_SYSROOT_RESTRICT, struct timeval *_SYSROOT_RESTRICT)
    _SYSROOT_SELECT(select);
int pselect(int, fd_set *_SYSROOT_RESTRICT, fd_set *_SYSROOT_RESTRICT, fd_set *_SYSROOT_RESTRICT,
            const struct timespec *_SYSROOT_RESTRICT, const sigset_t *_SYSROOT_RESTRICT) _SYSROOT_SELECT(pselect);

__END_DECLS

#endif
