/* Kernel queues: one place to wait for events of many kinds. See
 * kqueue(2). */
#ifndef _SYSROOT_SYS_EVENT_H
#define _SYSROOT_SYS_EVENT_H

#include <_darwin/timespec.h>
#include <stdint.h>
#include <sys/types.h>

/* The kinds. */
#define EVFILT_READ (-1)
#define EVFILT_WRITE (-2)
#define EVFILT_AIO (-3)
#define EVFILT_VNODE (-4)
#define EVFILT_PROC (-5)
#define EVFILT_SIGNAL (-6)
#define EVFILT_TIMER (-7)
#define EVFILT_MACHPORT (-8)
#define EVFILT_FS (-9)
#define EVFILT_USER (-10)
#define EVFILT_VM (-12)
#define EVFILT_EXCEPT (-15)

/* The first is packed to four bytes; the second needs no packing. */
#pragma pack(push, 4)
struct kevent {
    uintptr_t ident;
    int16_t filter;
    uint16_t flags;
    uint32_t fflags;
    intptr_t data;
    void *udata;
};
#pragma pack(pop)
struct kevent64_s {
    uint64_t ident;
    int16_t filter;
    uint16_t flags;
    uint32_t fflags;
    int64_t data;
    uint64_t udata;
    uint64_t ext[2];
};

#define EV_SET(event, identifier, kind, actions, filterflags, value, user) \
    do { \
        struct kevent *_sysroot_event = (event); \
        _sysroot_event->ident = (identifier); \
        _sysroot_event->filter = (kind); \
        _sysroot_event->flags = (actions); \
        _sysroot_event->fflags = (filterflags); \
        _sysroot_event->data = (value); \
        _sysroot_event->udata = (user); \
    } while (0)
#define EV_SET64(event, identifier, kind, actions, filterflags, value, user, ext0, ext1) \
    do { \
        struct kevent64_s *_sysroot_event = (event); \
        _sysroot_event->ident = (identifier); \
        _sysroot_event->filter = (kind); \
        _sysroot_event->flags = (actions); \
        _sysroot_event->fflags = (filterflags); \
        _sysroot_event->data = (value); \
        _sysroot_event->udata = (user); \
        _sysroot_event->ext[0] = (ext0); \
        _sysroot_event->ext[1] = (ext1); \
    } while (0)

/* What to do with an event... */
#define EV_ADD 0x0001
#define EV_DELETE 0x0002
#define EV_ENABLE 0x0004
#define EV_DISABLE 0x0008
#define EV_ONESHOT 0x0010
#define EV_CLEAR 0x0020
#define EV_RECEIPT 0x0040
#define EV_DISPATCH 0x0080
#define EV_UDATA_SPECIFIC 0x0100

/* ...and what is said of one that came. */
#define EV_EOF 0x8000
#define EV_ERROR 0x4000
#define EV_OOBAND 0x2000

/* fflags, by kind: EVFILT_USER... */
#define NOTE_TRIGGER 0x01000000
#define NOTE_FFNOP 0x00000000
#define NOTE_FFAND 0x40000000
#define NOTE_FFOR 0x80000000
#define NOTE_FFCOPY 0xc0000000
#define NOTE_FFCTRLMASK 0xc0000000
#define NOTE_FFLAGSMASK 0x00ffffff

/* ...EVFILT_READ and EVFILT_WRITE... */
#define NOTE_LOWAT 0x00000001

/* ...EVFILT_EXCEPT, for a socket's out-of-band data... */
#define NOTE_OOB 0x00000002

/* ...EVFILT_VNODE... */
#define NOTE_DELETE 0x00000001
#define NOTE_WRITE 0x00000002
#define NOTE_EXTEND 0x00000004
#define NOTE_ATTRIB 0x00000008
#define NOTE_LINK 0x00000010
#define NOTE_RENAME 0x00000020
#define NOTE_REVOKE 0x00000040
#define NOTE_NONE 0x00000080
#define NOTE_FUNLOCK 0x00000100

/* ...EVFILT_PROC... */
#define NOTE_EXIT 0x80000000
#define NOTE_FORK 0x40000000
#define NOTE_EXEC 0x20000000
#define NOTE_SIGNAL 0x08000000
#define NOTE_EXITSTATUS 0x04000000

/* ...and EVFILT_TIMER, whose data is in milliseconds without one. */
#define NOTE_SECONDS 0x00000001
#define NOTE_USECONDS 0x00000002
#define NOTE_NSECONDS 0x00000004
#define NOTE_ABSOLUTE 0x00000008
#define NOTE_LEEWAY 0x00000010
#define NOTE_CRITICAL 0x00000020
#define NOTE_BACKGROUND 0x00000040
#define NOTE_MACH_CONTINUOUS_TIME 0x00000080
#define NOTE_MACHTIME 0x00000100

/* flags of kevent64(). */
#define KEVENT_FLAG_NONE 0x000000
#define KEVENT_FLAG_IMMEDIATE 0x000001
#define KEVENT_FLAG_ERROR_EVENTS 0x000002

__BEGIN_DECLS

int kqueue(void);
int kevent(int, const struct kevent *, int, struct kevent *, int, const struct timespec *);
int kevent64(int, const struct kevent64_s *, int, struct kevent64_s *, int, unsigned int, const struct timespec *);

__END_DECLS

#endif
