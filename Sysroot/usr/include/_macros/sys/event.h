/* Function-like macros of <sys/event.h>: filling in an event record
 * (man 2 kqueue). */
#ifndef _SYSROOT_MACROS_SYS_EVENT_H_
#define _SYSROOT_MACROS_SYS_EVENT_H_

/* Set every field of the struct kevent at kevp. */
#define EV_SET(kevp, a, b, c, d, e, f) \
    do { \
        struct kevent *__sysroot_kev = (kevp); \
        __sysroot_kev->ident = (a); \
        __sysroot_kev->filter = (b); \
        __sysroot_kev->flags = (c); \
        __sysroot_kev->fflags = (d); \
        __sysroot_kev->data = (e); \
        __sysroot_kev->udata = (f); \
    } while (0)

/* Set every field of the struct kevent64_s at kevp; g and h are its two
 * extension values. */
#define EV_SET64(kevp, a, b, c, d, e, f, g, h) \
    do { \
        struct kevent64_s *__sysroot_kev = (kevp); \
        __sysroot_kev->ident = (a); \
        __sysroot_kev->filter = (b); \
        __sysroot_kev->flags = (c); \
        __sysroot_kev->fflags = (d); \
        __sysroot_kev->data = (e); \
        __sysroot_kev->udata = (f); \
        __sysroot_kev->ext[0] = (g); \
        __sysroot_kev->ext[1] = (h); \
    } while (0)

#endif
