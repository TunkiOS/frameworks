/* Waiting on a list of descriptors. POSIX <poll.h>; see poll(2). */
#ifndef _SYSROOT_SYS_POLL_H
#define _SYSROOT_SYS_POLL_H

#include <sys/cdefs.h>

typedef unsigned int nfds_t;

struct pollfd {
    int fd;
    short events;
    short revents;
};

/* What to wait for: input, by its priority, and room for output. */
#define POLLIN 0x0001
#define POLLPRI 0x0002
#define POLLOUT 0x0004
#define POLLRDNORM 0x0040
#define POLLWRNORM POLLOUT
#define POLLRDBAND 0x0080
#define POLLWRBAND 0x0100

/* What is reported whether or not it was asked for. */
#define POLLERR 0x0008
#define POLLHUP 0x0010
#define POLLNVAL 0x0020

__BEGIN_DECLS

int poll(struct pollfd *, nfds_t, int);

__END_DECLS

#endif
