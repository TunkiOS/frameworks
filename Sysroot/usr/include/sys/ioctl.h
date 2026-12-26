/* Requests to a device. See ioctl(2). */
#ifndef _SYSROOT_SYS_IOCTL_H
#define _SYSROOT_SYS_IOCTL_H

#include <sys/filio.h>
#include <sys/sockio.h>
#include <sys/ttycom.h>

__BEGIN_DECLS

int ioctl(int, unsigned long, ...);

__END_DECLS

#endif
